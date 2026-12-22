#!/usr/bin/env python3
"""The puzzle pool: every puzzle tools/generate_puzzles.py found, one file per board size (puzzle_pool/<size>.txt).

One puzzle per line: `moves cluster_size n_blocks n_irrelevant_blocks grid`, grid rows joined by '/'. An irrelevant
block is one whose removal doesn't lower the minimum moves; a puzzle without any is minimal (Fogleman's rule).

usage:
  puzzle_pool.py stats [--sizes 5,6,7] [--max-irrelevant N]
  puzzle_pool.py select --counts 5-19:2,20-29:3,30-40:2 [--sizes 5,6,7] [--max-irrelevant N] [--seed S]

select writes the picked puzzles to stdout in the src/puzzles.lua text format and the missing slots to stderr.
It skips symmetric twins (mirror image or transpose: they play the same) of picked puzzles and balances horizontal
and vertical special blocks. Each pick gets a random star name (tools/star_names.txt) not used in src/puzzles.lua.
"""

import argparse
import random
import sys
from dataclasses import dataclass
from pathlib import Path

import cluster_analysis
import solve

ROOT_DIR = Path(__file__).resolve().parent.parent
POOL_DIR = ROOT_DIR / "puzzle_pool"
PUZZLES_PATH = ROOT_DIR / "src" / "puzzles.lua"
STAR_NAMES_PATH = ROOT_DIR / "tools" / "star_names.txt"
SIZES = (5, 6, 7)


@dataclass(frozen=True)
class PoolEntry:
    moves: int
    cluster_size: int
    n_blocks: int
    n_irrelevant_blocks: int
    grid: str  # grid rows joined by '/'

    @property
    def size(self) -> int:
        return self.grid.count("/") + 1


def format_entry(entry: PoolEntry) -> str:
    return f"{entry.moves} {entry.cluster_size} {entry.n_blocks} {entry.n_irrelevant_blocks} {entry.grid}"


def parse_entry(line: str) -> PoolEntry:
    moves, cluster_size, n_blocks, n_irrelevant_blocks, grid = line.split()
    return PoolEntry(int(moves), int(cluster_size), int(n_blocks), int(n_irrelevant_blocks), grid)


def get_pool_path(size: int) -> Path:
    return POOL_DIR / f"{size}.txt"


def read_pool(size: int) -> list[PoolEntry]:
    path = get_pool_path(size)
    if path.exists():
        lines = path.read_text(encoding="utf-8").splitlines()
        return [parse_entry(line) for line in lines if line.strip() != ""]
    else:
        return []


def append_entries(size: int, entries: list[PoolEntry]) -> None:
    POOL_DIR.mkdir(exist_ok=True)
    with get_pool_path(size).open("a", encoding="utf-8") as pool_file:
        for entry in entries:
            pool_file.write(format_entry(entry) + "\n")


def format_puzzle_text(entry: PoolEntry, name: str) -> str:
    """One puzzle in the src/puzzles.lua format: a [[...]] string whose first line is `<minimum> <name>`."""
    rows = "\n".join(entry.grid.split("/"))
    return f"  [[\n{entry.moves} {name}\n{rows}\n]],"


def read_star_names() -> list[str]:
    lines = STAR_NAMES_PATH.read_text(encoding="utf-8").splitlines()
    return [line.strip() for line in lines if line.strip() != "" and not line.startswith("#")]


def read_used_names(path: Path = PUZZLES_PATH) -> set[str]:
    """The names of the puzzles in src/puzzles.lua (or another puzzle file)."""
    return {name for _, name, _ in solve.read_puzzles(path) if name is not None}


def pick_names(n_names: int, used_names: set[str], rng: random.Random) -> list[str]:
    """n_names random star names, none of them in used_names."""
    names = sorted(set(read_star_names()) - used_names)
    if len(names) < n_names:
        sys.exit(f"only {len(names)} unused star names left, {n_names} needed")
    else:
        return rng.sample(names, n_names)


def parse_counts(counts_text: str) -> dict[int, int]:
    """'5-19:2,20-29:3' -> {5: 2, ..., 19: 2, 20: 3, ..., 29: 3}"""
    counts = {}
    for part in counts_text.split(","):
        moves_text, count_text = part.split(":")
        if "-" in moves_text:
            first_text, last_text = moves_text.split("-")
        else:
            first_text, last_text = moves_text, moves_text
        for moves in range(int(first_text), int(last_text) + 1):
            counts[moves] = int(count_text)
    return counts


def is_horizontal_special(grid: str) -> bool:
    return "$$" in grid  # rows are joined by '/', so a vertical special block never shows "$$"


def transpose(grid_rows: list[str]) -> list[str]:
    return ["".join(grid_row[col] for grid_row in grid_rows) for col in range(len(grid_rows))]


def get_puzzle_grid(grid_rows: list[str]) -> str:
    """The grid of the fully unsolved position of the cluster the grid belongs to."""
    board, state = cluster_analysis.from_grid_rows(grid_rows)
    cluster = cluster_analysis.explore(board, state)
    return "/".join(cluster_analysis.to_grid_rows(board, cluster.puzzle_state))


def get_symmetry_key(grid: str) -> str:
    """Equal for symmetric twins, which play the same: the puzzle, its mirror image that keeps the exit side (rows
    reversed for a horizontal special block, columns reversed for a vertical one) and the transposes of both (exit
    right <-> bottom). The key is the smallest of their puzzle grids."""
    grid_rows = grid.split("/")
    if is_horizontal_special(grid):
        mirrored_rows = grid_rows[::-1]
    else:
        mirrored_rows = [grid_row[::-1] for grid_row in grid_rows]
    variants = [grid_rows, mirrored_rows, transpose(grid_rows), transpose(mirrored_rows)]
    return min(get_puzzle_grid(variant) for variant in variants)


def pop_pick(candidates_by_group: dict[tuple[int, bool], list[PoolEntry]], size: int,
             n_picks_by_orientation: dict[bool, int], picked_keys: set[str]) -> PoolEntry | None:
    """Takes a candidate of the size: of the special block orientation picked less often so far if possible, never a
    symmetric twin of a picked puzzle. None when the size has no candidate left."""
    orientations = sorted((True, False), key=lambda is_horizontal: n_picks_by_orientation[is_horizontal])
    pick = None
    for is_horizontal in orientations:
        candidates = candidates_by_group.get((size, is_horizontal), [])
        while pick is None and candidates:
            candidate = candidates.pop()
            key = get_symmetry_key(candidate.grid)
            if key not in picked_keys:
                picked_keys.add(key)
                n_picks_by_orientation[is_horizontal] += 1
                pick = candidate
    return pick


def select_entries(entries: list[PoolEntry], counts: dict[int, int], sizes: list[int], max_irrelevant: int,
                   rng: random.Random) -> tuple[list[PoolEntry], dict[int, int]]:
    """Picks counts[moves] puzzles per move count, taking the sizes in turn (shuffled per move count) so they spread,
    balancing horizontal and vertical special blocks and skipping symmetric twins of picked puzzles.
    Returns the picks (ordered by moves) and the number of missing puzzles per move count."""
    picks = []
    picked_keys = set()
    n_picks_by_orientation = {True: 0, False: 0}
    n_missing_by_moves = {}
    for moves, count in sorted(counts.items()):
        candidates_by_group = {}  # (size, is_horizontal_special) -> candidates, shuffled
        for entry in entries:
            if entry.moves == moves and entry.size in sizes and entry.n_irrelevant_blocks <= max_irrelevant:
                candidates_by_group.setdefault((entry.size, is_horizontal_special(entry.grid)), []).append(entry)
        for candidates in candidates_by_group.values():
            rng.shuffle(candidates)
        size_order = list(sizes)
        rng.shuffle(size_order)
        n_picked = 0
        is_exhausted = False
        while n_picked < count and not is_exhausted:
            is_exhausted = True
            for size in size_order:
                if n_picked < count:
                    pick = pop_pick(candidates_by_group, size, n_picks_by_orientation, picked_keys)
                    if pick is not None:
                        picks.append(pick)
                        n_picked += 1
                        is_exhausted = False
        if n_picked < count:
            n_missing_by_moves[moves] = count - n_picked
    return picks, n_missing_by_moves


def print_stats(entries: list[PoolEntry], sizes: list[int], max_irrelevant: int) -> None:
    """Table of puzzle counts by moves and size: '<with at most max_irrelevant irrelevant blocks> / <all>'."""
    print(f"puzzles with at most {max_irrelevant} irrelevant blocks / all puzzles")
    print("moves" + "".join(f"{f'{size}x{size}':>14}" for size in sizes))
    all_moves = sorted({entry.moves for entry in entries})
    for moves in all_moves:
        cells = []
        for size in sizes:
            same = [entry for entry in entries if entry.moves == moves and entry.size == size]
            n_selectable = sum(1 for entry in same if entry.n_irrelevant_blocks <= max_irrelevant)
            cells.append(f"{f'{n_selectable} / {len(same)}':>14}")
        print(f"{moves:>5}" + "".join(cells))
    totals = []
    for size in sizes:
        same = [entry for entry in entries if entry.size == size]
        n_selectable = sum(1 for entry in same if entry.n_irrelevant_blocks <= max_irrelevant)
        totals.append(f"{f'{n_selectable} / {len(same)}':>14}")
    print("total" + "".join(totals))


def main() -> None:
    parser = argparse.ArgumentParser(description="Show or select puzzles from the puzzle pool.")
    subparsers = parser.add_subparsers(dest="command", required=True)
    for command in ("stats", "select"):
        subparser = subparsers.add_parser(command)
        subparser.add_argument("--sizes", default="5,6,7", help="board sizes, e.g. 5,6,7")
        subparser.add_argument("--max-irrelevant", type=int, default=0,
                               help="most irrelevant blocks a puzzle may have (0: minimal puzzles only)")
        if command == "select":
            subparser.add_argument("--counts", required=True, help="puzzles per move count, e.g. 5-19:2,20-29:3")
            subparser.add_argument("--seed", type=int, default=1)
    args = parser.parse_args()
    sizes = [int(size_text) for size_text in args.sizes.split(",")]
    entries = [entry for size in sizes for entry in read_pool(size)]
    if args.command == "stats":
        print_stats(entries, sizes, args.max_irrelevant)
    else:
        picks, n_missing_by_moves = select_entries(entries, parse_counts(args.counts), sizes, args.max_irrelevant,
                                                   random.Random(args.seed))
        names = pick_names(len(picks), read_used_names(), random.Random(args.seed))
        for entry, name in zip(picks, names):
            print(format_puzzle_text(entry, name))
        for moves, n_missing in n_missing_by_moves.items():
            print(f"missing: {n_missing} puzzle(s) with {moves} moves", file=sys.stderr)
        n_horizontal = sum(1 for entry in picks if is_horizontal_special(entry.grid))
        print(f"selected {len(picks)} (special block horizontal {n_horizontal}, vertical {len(picks) - n_horizontal}), "
              f"missing {sum(n_missing_by_moves.values())}", file=sys.stderr)


if __name__ == "__main__":
    main()
