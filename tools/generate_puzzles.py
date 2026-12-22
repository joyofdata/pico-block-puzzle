#!/usr/bin/env python3
# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""Generates sliding-block puzzles and collects them in the puzzle pool (puzzle_pool/<size>.txt).

The search is simulated annealing, after M. Fogleman's generator: a board is changed at random (add, remove or
relocate a block), scored by the moves of its cluster's fully unsolved position, and the change is kept when it
scores better, or worse with a probability that falls over time. The next change starts from that fully unsolved
position. Each job (a process per CPU core) runs its own search.

Every cluster the search visits becomes a candidate, so no work is wasted. A candidate is its cluster's fully
unsolved position. It is dropped when it breaks Fogleman's rules: a full line, or a block in the special block's lane.
Otherwise it goes to the pool with its number of irrelevant blocks (blocks whose removal doesn't lower the moves).
If it has irrelevant blocks, its minimal version (all irrelevant blocks removed) goes to the pool too.

usage: generate_puzzles.py --size 6 [--moves 34 --n 2] [--max-irrelevant 0] [--minutes 10] [--jobs 12] [--seed 1]
       (see --help for the tuning options)

With --moves it runs until the pool holds n such puzzles (or the time is up) and prints them in the src/puzzles.lua
text format, each with a random star name not used in src/puzzles.lua. Without --moves it fills the pool for the
given time, aiming for as many moves as possible.
"""

import argparse
import math
import multiprocessing
import os
import queue
import random
import sys
import time
from collections import Counter

import cluster_analysis
from cluster_analysis import Block
from puzzle_pool import PoolEntry, append_entries, format_puzzle_text, pick_names, read_pool, read_used_names

SPECIAL_LENGTH = 2
MIN_TEMPERATURE = 0.5  # Fogleman's anneal.go (his start temperature: 20)
WORST_ENERGY = 100.0  # unsolvable or too big a cluster
STATS_INTERVAL_S = 1.0

Layout = list[tuple[Block, int]]  # blocks with their offsets; the special block first


def get_taken_cells(size: int, layout: Layout) -> set[int]:
    return {cell for block, offset in layout for cell in cluster_analysis.get_cells(size, block, offset)}


def make_start_layout(rng: random.Random, size: int) -> Layout:
    """Only the special block: random orientation, lane and offset."""
    special = Block(rng.random() < 0.5, rng.randrange(size), SPECIAL_LENGTH, True)
    return [(special, rng.randrange(size - SPECIAL_LENGTH + 1))]


def add_random_block(rng: random.Random, size: int, layout: Layout) -> Layout | None:
    """Adds a block of length 2..size-1 at a random free spot (not in the special block's lane and orientation).
    Returns None when 20 tries found no spot."""
    special = layout[0][0]
    taken_cells = get_taken_cells(size, layout)
    new_layout = None
    n_tries = 0
    while new_layout is None and n_tries < 20:
        n_tries += 1
        length = rng.randint(2, size - 1)
        block = Block(rng.random() < 0.5, rng.randrange(size), length)
        offset = rng.randrange(size - length + 1)
        is_in_special_lane = block.is_horizontal == special.is_horizontal and block.lane == special.lane
        is_free = not taken_cells.intersection(cluster_analysis.get_cells(size, block, offset))
        if is_free and not is_in_special_lane:
            new_layout = layout + [(block, offset)]
    return new_layout


def mutate(rng: random.Random, size: int, layout: Layout, max_blocks: int) -> Layout | None:
    """Adds, removes or relocates one block; None when the chosen change isn't possible."""
    kind = rng.randrange(3)
    if kind == 0:
        if len(layout) < max_blocks:
            return add_random_block(rng, size, layout)
        else:
            return None
    elif len(layout) > 1:
        removed_i = rng.randrange(1, len(layout))
        reduced_layout = layout[:removed_i] + layout[removed_i + 1:]
        if kind == 1:
            return reduced_layout
        else:
            return add_random_block(rng, size, reduced_layout)
    else:
        return None


class Job:
    """One annealing search: evaluates layouts and sends new pool entries to the main process."""

    def __init__(self, args: argparse.Namespace, job_i: int, known_grids: set[str], messages: multiprocessing.Queue):
        self.args = args
        self.rng = random.Random(args.seed * 1000 + job_i)
        self.seen_grids = set(known_grids)
        self.messages = messages
        self.n_evaluations = 0
        self.n_states = 0
        self.n_too_big = 0

    def make_entry(self, board, cluster, n_irrelevant_blocks: int) -> PoolEntry:
        grid = "/".join(cluster_analysis.to_grid_rows(board, cluster.puzzle_state))
        return PoolEntry(cluster.moves, cluster.n_states, len(board.blocks), n_irrelevant_blocks, grid)

    def add_candidate(self, board, cluster) -> None:
        """Sends the cluster's puzzle (and its minimal version) to the main process if new and within the rules."""
        is_wanted = (cluster.moves >= self.args.min_moves
                     and not cluster_analysis.has_full_line(board, cluster.puzzle_state)
                     and not cluster_analysis.has_block_in_special_lane(board))
        grid = "/".join(cluster_analysis.to_grid_rows(board, cluster.puzzle_state))
        if is_wanted and grid not in self.seen_grids:
            self.seen_grids.add(grid)
            irrelevant_block_is = cluster_analysis.find_irrelevant_blocks(board, cluster.puzzle_state, cluster.moves)
            entries = [self.make_entry(board, cluster, len(irrelevant_block_is))]
            if irrelevant_block_is:
                minimal = cluster_analysis.make_minimal(board, cluster, self.args.max_states)
                if minimal is not None:
                    minimal_board, minimal_cluster = minimal
                    minimal_entry = self.make_entry(minimal_board, minimal_cluster, 0)
                    if minimal_cluster.moves >= self.args.min_moves and minimal_entry.grid not in self.seen_grids:
                        self.seen_grids.add(minimal_entry.grid)
                        entries.append(minimal_entry)
            self.messages.put(("entries", entries))

    def evaluate(self, layout: Layout) -> tuple[float, Layout]:
        """Energy of a layout (lower is better: distance to the target moves, or -moves without a target) and the
        layout to continue from: the cluster's fully unsolved position, if solvable."""
        self.n_evaluations += 1
        board, state = cluster_analysis.make_board(self.args.size, layout)
        cluster = cluster_analysis.explore(board, state, self.args.max_states)
        if cluster is None:
            self.n_too_big += 1
            self.n_states += self.args.max_states
            return WORST_ENERGY, layout
        else:
            self.n_states += cluster.n_states
            if cluster.moves is None:
                return WORST_ENERGY, layout
            else:
                self.add_candidate(board, cluster)
                layout = list(zip(board.blocks, cluster_analysis.decode_state(board, cluster.puzzle_state)))
                if self.args.moves is None:
                    return -cluster.moves, layout
                else:
                    return abs(cluster.moves - self.args.moves), layout

    def run(self, deadline: float, stop_event) -> None:
        last_stats_time = time.monotonic()
        is_done = False
        while not is_done:
            energy, layout = self.evaluate(make_start_layout(self.rng, self.args.size))
            step_i = 0
            while step_i < self.args.run_length and not is_done:
                max_temperature = self.args.max_temperature
                temperature = max_temperature * (MIN_TEMPERATURE / max_temperature) ** (step_i / self.args.run_length)
                new_layout = mutate(self.rng, self.args.size, layout, self.args.max_blocks)
                if new_layout is not None:
                    new_energy, new_layout = self.evaluate(new_layout)
                    change = new_energy - energy
                    if change <= 0 or self.rng.random() < math.exp(-change / temperature):
                        layout, energy = new_layout, new_energy
                step_i += 1
                now = time.monotonic()
                if now - last_stats_time >= STATS_INTERVAL_S:
                    self.send_stats()
                    last_stats_time = now
                is_out_of_evaluations = (self.args.max_evaluations is not None
                                         and self.n_evaluations >= self.args.max_evaluations)
                is_done = now >= deadline or stop_event.is_set() or is_out_of_evaluations
        self.send_stats()

    def send_stats(self) -> None:
        self.messages.put(("stats", self.n_evaluations, self.n_states, self.n_too_big))
        self.n_evaluations = 0
        self.n_states = 0
        self.n_too_big = 0


def run_job(args, job_i, known_grids, messages, deadline, stop_event) -> None:
    Job(args, job_i, known_grids, messages).run(deadline, stop_event)


def get_selectable(entries: list[PoolEntry], args: argparse.Namespace) -> list[PoolEntry]:
    return [entry for entry in entries
            if entry.moves == args.moves and entry.n_irrelevant_blocks <= args.max_irrelevant]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Generate sliding-block puzzles into the puzzle pool.")
    parser.add_argument("--size", type=int, required=True, choices=(5, 6, 7), help="board size")
    parser.add_argument("--moves", type=int, help="target minimum moves; without it: as many as possible")
    parser.add_argument("--n", type=int, default=1, help="with --moves: stop when the pool holds this many")
    parser.add_argument("--max-irrelevant", type=int, default=0,
                        help="with --moves: most irrelevant blocks a counted puzzle may have (0: minimal only)")
    parser.add_argument("--minutes", type=float, default=10.0, help="time limit")
    parser.add_argument("--jobs", type=int, default=os.cpu_count(), help="parallel searches (processes)")
    parser.add_argument("--seed", type=int, default=1, help="random seed; job i uses seed * 1000 + i")
    parser.add_argument("--max-blocks", type=int, help="most blocks on the board, incl. the special one "
                        "(default: 2 * size)")
    parser.add_argument("--max-states", type=int, default=200_000,
                        help="clusters with more positions are skipped (memory and time)")
    parser.add_argument("--run-length", type=int, default=1000, help="evaluations per annealing run")
    parser.add_argument("--max-temperature", type=float, default=5.0,
                        help="start temperature of each run; it falls to 0.5")
    parser.add_argument("--min-moves", type=int, default=5, help="puzzles with fewer moves don't go to the pool")
    parser.add_argument("--max-evaluations", type=int, help="per job; for repeatable runs (with a fixed seed)")
    args = parser.parse_args()
    if args.max_blocks is None:
        args.max_blocks = 2 * args.size
    return args


def main() -> None:
    args = parse_args()
    pool_entries = read_pool(args.size)
    known_grids = {entry.grid for entry in pool_entries}
    is_target_reached = args.moves is not None and len(get_selectable(pool_entries, args)) >= args.n
    new_entries = []
    n_evaluations = 0
    n_states = 0
    n_too_big = 0
    start_time = time.monotonic()
    if not is_target_reached:
        deadline = start_time + args.minutes * 60
        messages = multiprocessing.Queue()
        stop_event = multiprocessing.Event()
        jobs = [multiprocessing.Process(target=run_job, args=(args, job_i, known_grids, messages, deadline, stop_event))
                for job_i in range(args.jobs)]
        for job in jobs:
            job.start()
        while any(job.is_alive() for job in jobs) or not messages.empty():
            try:
                message = messages.get(timeout=0.5)
            except queue.Empty:
                message = None
            if message is not None and message[0] == "entries":
                entries = [entry for entry in message[1] if entry.grid not in known_grids]
                known_grids.update(entry.grid for entry in entries)
                append_entries(args.size, entries)
                pool_entries.extend(entries)
                new_entries.extend(entries)
                if args.moves is not None and len(get_selectable(pool_entries, args)) >= args.n:
                    stop_event.set()
            elif message is not None:
                n_evaluations += message[1]
                n_states += message[2]
                n_too_big += message[3]
        for job in jobs:
            job.join()
    print_summary(args, new_entries, n_evaluations, n_states, n_too_big, time.monotonic() - start_time)
    if args.moves is not None:
        selectable = get_selectable(pool_entries, args)
        picks = selectable[:args.n]
        names = pick_names(len(picks), read_used_names(), random.Random(args.seed))
        for entry, name in zip(picks, names):
            print(format_puzzle_text(entry, name))
        if len(selectable) < args.n:
            print(f"found {len(selectable)} of {args.n} puzzles with {args.moves} moves", file=sys.stderr)


def print_summary(args, new_entries: list[PoolEntry], n_evaluations: int, n_states: int, n_too_big: int,
                  elapsed_s: float) -> None:
    """Speed and the new pool entries per move count, to stderr (stdout holds only puzzle texts)."""
    elapsed_s = max(elapsed_s, 1e-9)
    n_minimal = sum(1 for entry in new_entries if entry.n_irrelevant_blocks == 0)
    lines = [
        f"size {args.size}, {args.jobs} jobs, {elapsed_s:.0f} s",
        f"evaluations: {n_evaluations} ({n_evaluations / elapsed_s:.0f}/s), too big: {n_too_big}",
        f"positions explored: {n_states} ({n_states / elapsed_s:.0f}/s)",
        f"new pool entries: {len(new_entries)} ({len(new_entries) / elapsed_s * 60:.0f}/min), minimal: {n_minimal}",
    ]
    moves_counts = Counter(entry.moves for entry in new_entries)
    minimal_counts = Counter(entry.moves for entry in new_entries if entry.n_irrelevant_blocks == 0)
    if moves_counts:
        lines.append("moves: minimal / all")
        lines.extend(f"{moves:>5}: {minimal_counts[moves]} / {moves_counts[moves]}" for moves in sorted(moves_counts))
    print("\n".join(lines), file=sys.stderr)


if __name__ == "__main__":
    main()
