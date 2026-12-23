#!/usr/bin/env python3
# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""The puzzle pool: every puzzle tools/generate_puzzles.py found, one file per board size (puzzle_pool/<size>.txt).

One puzzle per line: `moves cluster_size n_blocks n_irrelevant_blocks grid`, grid rows joined by '/'. An irrelevant
block is one whose removal doesn't lower the minimum moves; a puzzle without any is minimal (Fogleman's rule).

How interesting a puzzle is (cluster_analysis.Interest) is measured when select --interesting first needs it and kept in
puzzle_pool/<size>_interest.txt, one puzzle per line: `n_counterintuitive_moves n_exit_blocking_moves
n_special_back_moves n_blocks_on_exit_path n_blocks_moved_once grid` ('-' = too many solutions to count).

usage:
  puzzle_pool.py stats [--sizes 5,6,7] [--max-irrelevant N]
  puzzle_pool.py select --counts 5-19:2,20-29:3,30-40:2 [--sizes 5,6,7] [--max-irrelevant N] [--seed S]
                        [--min-blocks N] [--interesting] [--min-distance N] [--replace]

select writes the picked puzzles to stdout in the src/puzzles.lua text format and the missing slots and a summary to
stderr. Each pick is the candidate that differs most from the picks so far (cells of another class: empty, block start
or rest by orientation, special block; over the symmetric variants). It skips symmetric twins (mirror image or
transpose: they play the same) of picked puzzles and balances horizontal and vertical special blocks. --interesting
takes only puzzles that pass cluster_analysis.is_interesting and also balances their profiles (get_profile), so that
the picks play differently too. Each pick gets a random star name (tools/star_names.txt) not used in src/puzzles.lua
(--replace: any).
"""

import argparse
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from dataclasses import dataclass
from pathlib import Path

import cluster_analysis
import solve
from cluster_analysis import Interest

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


def get_interest_path(size: int) -> Path:
    return POOL_DIR / f"{size}_interest.txt"


def format_interest(grid: str, interest: Interest) -> str:
    n_blocks_moved_once = "-" if interest.n_blocks_moved_once is None else interest.n_blocks_moved_once
    return (f"{interest.n_counterintuitive_moves} {interest.n_exit_blocking_moves} {interest.n_special_back_moves} "
            f"{interest.n_blocks_on_exit_path} {n_blocks_moved_once} {grid}")


def parse_interest(line: str) -> tuple[str, Interest]:
    *count_texts, moved_once_text, grid = line.split()
    n_blocks_moved_once = None if moved_once_text == "-" else int(moved_once_text)
    return grid, Interest(*map(int, count_texts), n_blocks_moved_once)


def measure_grid(grid: str) -> Interest:
    board, state = cluster_analysis.from_grid_rows(grid.split("/"))
    return cluster_analysis.measure_interest(board, cluster_analysis.explore(board, state, is_keeping_states=True))


def get_interests(entries: list[PoolEntry]) -> dict[str, Interest]:
    """The interest per grid: read from the interest files, missing ones measured on all CPU cores and appended."""
    interests = {}
    for size in sorted({entry.size for entry in entries}):
        path = get_interest_path(size)
        if path.exists():
            interests.update(map(parse_interest, path.read_text(encoding="utf-8").splitlines()))
        missing_grids = [entry.grid for entry in entries if entry.size == size and entry.grid not in interests]
        if missing_grids:
            print(f"measuring {len(missing_grids)} puzzles of size {size}", file=sys.stderr)
            with ProcessPoolExecutor() as executor, path.open("a", encoding="utf-8") as interest_file:
                for grid, interest in zip(missing_grids, executor.map(measure_grid, missing_grids, chunksize=8)):
                    interests[grid] = interest
                    interest_file.write(format_interest(grid, interest) + "\n")
    return interests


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


def get_variants(grid: str) -> list[list[str]]:
    """The grid rows of the puzzle and of its symmetric twins: the mirror image that keeps the exit side (rows reversed
    for a horizontal special block, columns reversed for a vertical one) and the transposes of both."""
    grid_rows = grid.split("/")
    if is_horizontal_special(grid):
        mirrored_rows = grid_rows[::-1]
    else:
        mirrored_rows = [grid_row[::-1] for grid_row in grid_rows]
    return [grid_rows, mirrored_rows, transpose(grid_rows), transpose(mirrored_rows)]


def get_symmetry_key(grid: str) -> str:
    """Equal for symmetric twins, which play the same (see get_variants). The key is the smallest of their puzzle
    grids."""
    return min(get_puzzle_grid(variant) for variant in get_variants(grid))


CellMasks = tuple[int, ...]  # one bit mask of cells per class; a cell in no mask is empty
NO_PICK_DISTANCE = 10**9  # a candidate's distance before any pick of its size


def get_cell_masks(grid_rows: list[str]) -> CellMasks:
    """Bit masks of the cells per class: horizontal block start, horizontal block rest, vertical block start, vertical
    block rest, special block. The start is a block's top-left cell."""
    masks = [0] * 5
    seen_chars = set()
    for row, grid_row in enumerate(grid_rows):
        for col, char in enumerate(grid_row):
            bit = 1 << (row * len(grid_row) + col)
            if char == solve.SPECIAL_CHAR:
                masks[4] |= bit
            elif char != solve.EMPTY_CHAR:
                is_horizontal = grid_row.count(char) > 1  # a vertical block has one cell per row
                class_i = (0 if is_horizontal else 2) + (1 if char in seen_chars else 0)
                masks[class_i] |= bit
                seen_chars.add(char)
    return tuple(masks)


def get_distance(masks: CellMasks, other_masks: CellMasks) -> int:
    """Number of cells whose class differs."""
    differing_cells = 0
    for mask, other_mask in zip(masks, other_masks):
        differing_cells |= mask ^ other_mask
    return differing_cells.bit_count()


def get_variant_masks(grid: str) -> list[CellMasks]:
    return [get_cell_masks(variant) for variant in get_variants(grid)]


def get_symmetric_distance(variant_masks: list[CellMasks], other_variant_masks: list[CellMasks]) -> int:
    """The smallest distance between two puzzles over their symmetric variants (get_variant_masks). Compares both ways,
    as mirroring moves the blocks' start cells: A to B's variants and B to A's variants can differ."""
    return min(min(get_distance(variant_masks[0], masks) for masks in other_variant_masks),
               min(get_distance(other_variant_masks[0], masks) for masks in variant_masks))


Profile = tuple[int, int, bool, bool]


def get_profile(entry: PoolEntry, interest: Interest) -> Profile:
    """How a puzzle plays, roughly: the special block's distance from the board's edge, the number of blocks on the exit
    path, and the kinds of counterintuitive moves every shortest solution needs (exit-blocking, special block back)."""
    lane = cluster_analysis.from_grid_rows(entry.grid.split("/"))[0].blocks[0].lane
    return (min(lane, entry.size - 1 - lane), interest.n_blocks_on_exit_path, interest.n_exit_blocking_moves > 0,
            interest.n_special_back_moves > 0)


@dataclass
class Candidate:
    entry: PoolEntry
    variant_masks: list[CellMasks]
    profile: Profile | None  # None: not balanced
    tie_breaker: float
    distance: int  # to the nearest pick so far


@dataclass
class Selection:
    picks: list[PoolEntry]  # ordered by moves
    n_missing_by_moves: dict[int, int]
    n_near_skipped: int  # closer than min_distance to a pick
    n_twins_skipped: int  # symmetric twins of picks


def select_entries(entries: list[PoolEntry], counts: dict[int, int], sizes: list[int], max_irrelevant: int,
                   rng: random.Random, min_blocks: int = 0, interests: dict[str, Interest] | None = None,
                   min_distance: int = 0, max_candidates: int = 400) -> Selection:
    """Picks counts[moves] puzzles per move count, as different from each other as possible: in turns over the move
    counts (highest first, as they have the fewest candidates), each takes the candidate farthest
    (get_symmetric_distance) from all picks so far, of any move count. Sizes spread and horizontal and vertical special
    blocks balance: the size picked least for the move count and the orientation picked least overall go first. With
    interests (by grid) only interesting puzzles are candidates, and the profile picked least goes next. Symmetric twins
    of picks and candidates closer than min_distance to a pick are skipped. Move counts with more than max_candidates
    candidates are sampled."""
    candidates_by_moves = {}
    for moves in sorted(counts):
        same = [entry for entry in entries if entry.moves == moves and entry.size in sizes
                and entry.n_irrelevant_blocks <= max_irrelevant and entry.n_blocks >= min_blocks
                and (interests is None or cluster_analysis.is_interesting(moves, interests[entry.grid]))]
        if len(same) > max_candidates:
            same = rng.sample(same, max_candidates)
        candidates_by_moves[moves] = [
            Candidate(entry, get_variant_masks(entry.grid),
                      None if interests is None else get_profile(entry, interests[entry.grid]), rng.random(),
                      NO_PICK_DISTANCE) for entry in same]
    picks = []
    picked_keys = set()
    n_picks_by_orientation = {True: 0, False: 0}
    n_picks_by_moves_and_size = {}
    n_picks_by_profile = {}
    n_near_skipped = 0
    n_twins_skipped = 0
    n_needed_by_moves = dict(counts)
    is_progressing = True
    while is_progressing:
        is_progressing = False
        for moves in sorted(counts, reverse=True):
            candidates = candidates_by_moves[moves]
            pick = None
            pick_key = None
            pick_profile = None
            pick_variant_masks = None
            while n_needed_by_moves[moves] > 0 and pick is None and candidates:
                best = max(candidates, key=lambda candidate: (
                    -n_picks_by_moves_and_size.get((moves, candidate.entry.size), 0),
                    -n_picks_by_orientation[is_horizontal_special(candidate.entry.grid)],
                    -n_picks_by_profile.get(candidate.profile, 0),
                    candidate.distance, candidate.tie_breaker))
                candidates.remove(best)
                key = get_symmetry_key(best.entry.grid) if best.distance > 0 else None
                if key is None or key in picked_keys:
                    n_twins_skipped += 1
                else:
                    pick, pick_key = best.entry, key
                    pick_profile, pick_variant_masks = best.profile, best.variant_masks
            if pick is not None:
                picks.append(pick)
                picked_keys.add(pick_key)
                n_picks_by_orientation[is_horizontal_special(pick.grid)] += 1
                moves_and_size = (moves, pick.size)
                n_picks_by_moves_and_size[moves_and_size] = n_picks_by_moves_and_size.get(moves_and_size, 0) + 1
                n_picks_by_profile[pick_profile] = n_picks_by_profile.get(pick_profile, 0) + 1
                n_needed_by_moves[moves] -= 1
                is_progressing = True
                for other_moves, other_candidates in candidates_by_moves.items():
                    for candidate in other_candidates:
                        if candidate.entry.size == pick.size:
                            distance = get_symmetric_distance(candidate.variant_masks, pick_variant_masks)
                            candidate.distance = min(candidate.distance, distance)
                    far_candidates = [candidate for candidate in other_candidates if candidate.distance >= min_distance]
                    n_near_skipped += len(other_candidates) - len(far_candidates)
                    candidates_by_moves[other_moves] = far_candidates
    n_missing_by_moves = {moves: n_needed for moves, n_needed in n_needed_by_moves.items() if n_needed > 0}
    return Selection(sorted(picks, key=lambda entry: entry.moves), n_missing_by_moves, n_near_skipped, n_twins_skipped)


def get_nearest_distances(picks: list[PoolEntry]) -> list[int]:
    """For each pick: the distance to the nearest other pick of the same size."""
    variant_masks_by_pick = [get_variant_masks(pick.grid) for pick in picks]
    nearest_distances = []
    for i, pick in enumerate(picks):
        distances = [get_symmetric_distance(variant_masks_by_pick[i], variant_masks_by_pick[j])
                     for j, other in enumerate(picks) if j != i and other.size == pick.size]
        nearest_distances.append(min(distances, default=0))
    return nearest_distances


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
            subparser.add_argument("--min-blocks", type=int, default=0,
                                   help="fewest blocks a puzzle may have, incl. the special block")
            subparser.add_argument("--interesting", action="store_true",
                                   help="only interesting puzzles (tools/README.md), with balanced profiles")
            subparser.add_argument("--min-distance", type=int, default=0, metavar="N",
                                   help="skip puzzles that differ from a picked one in fewer than N cells")
            subparser.add_argument("--replace", action="store_true",
                                   help="the picks replace src/puzzles.lua: its names may be used again")
    args = parser.parse_args()
    sizes = [int(size_text) for size_text in args.sizes.split(",")]
    entries = [entry for size in sizes for entry in read_pool(size)]
    if args.command == "stats":
        print_stats(entries, sizes, args.max_irrelevant)
    else:
        counts = parse_counts(args.counts)
        interests = None
        if args.interesting:
            interests = get_interests([entry for entry in entries if entry.moves in counts
                                       and entry.n_irrelevant_blocks <= args.max_irrelevant
                                       and entry.n_blocks >= args.min_blocks])
        selection = select_entries(entries, counts, sizes, args.max_irrelevant, random.Random(args.seed),
                                   args.min_blocks, interests, args.min_distance)
        picks = selection.picks
        used_names = set() if args.replace else read_used_names()
        names = pick_names(len(picks), used_names, random.Random(args.seed))
        for entry, name in zip(picks, names):
            print(format_puzzle_text(entry, name))
        for moves, n_missing in selection.n_missing_by_moves.items():
            print(f"missing: {n_missing} puzzle(s) with {moves} moves", file=sys.stderr)
        n_horizontal = sum(1 for entry in picks if is_horizontal_special(entry.grid))
        nearest_distances = sorted(get_nearest_distances(picks))
        n_blocks_list = [entry.n_blocks for entry in picks]
        print(f"selected {len(picks)} (special block horizontal {n_horizontal}, vertical {len(picks) - n_horizontal}), "
              f"missing {sum(selection.n_missing_by_moves.values())}", file=sys.stderr)
        if picks:
            print(f"skipped: {selection.n_near_skipped} too near, {selection.n_twins_skipped} twins; blocks per "
                  f"puzzle {min(n_blocks_list)}..{max(n_blocks_list)}; cells differing from the nearest other pick: "
                  f"min {nearest_distances[0]}, median {nearest_distances[len(picks) // 2]}", file=sys.stderr)


if __name__ == "__main__":
    main()
