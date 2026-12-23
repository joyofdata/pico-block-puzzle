#!/usr/bin/env python3
# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""Tests of the puzzle generation toolset. tools/solve.py (an independent, slower solver) checks the fast model.

usage: python3 tools/test_puzzle_generation.py
"""

import random
import tempfile
import unittest
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import cluster_analysis
import generate_puzzles
import puzzle_pool
import solve
from puzzle_pool import PoolEntry

PUZZLES_PATH = Path(__file__).resolve().parent.parent / "src" / "puzzles.lua"


def solve_with_checker(grid_rows: list[str]) -> int | None:
    moves = solve.solve_grid(grid_rows)
    return None if moves is None else len(moves)


def get_all_moves(grid_rows: list[str]) -> tuple[int | None, int | None, int | None]:
    """The minimum moves by the checker, by solve_moves and by explore."""
    board, state = cluster_analysis.from_grid_rows(grid_rows)
    return (solve_with_checker(grid_rows), cluster_analysis.solve_moves(board, state),
            cluster_analysis.explore(board, state).start_moves)


def get_shortest_solutions(grid_rows: list[str], max_solutions: int) -> list[list[tuple]] | None:
    """Every shortest solution with the slow checker's model, each as its positions tuples from the start until the exit
    path is free. None when there are more than max_solutions or the puzzle can't be solved."""
    size = len(grid_rows)
    blocks, start_positions = solve.read_blocks(grid_rows)
    solutions = [[start_positions]]
    seen = {start_positions}
    finished = []
    while solutions and not finished and len(solutions) <= max_solutions:
        next_solutions = []
        for solution in solutions:
            for index, block in enumerate(blocks):
                taken_cells = solve.get_taken_cells(blocks, solution[-1], index)
                if block.is_special and solve.can_exit(size, block, solution[-1][index], taken_cells):
                    finished.append(solution)
                for step in (-1, 1):
                    position = solution[-1][index]
                    is_free = True
                    while is_free:
                        position = ((position[0] + step, position[1]) if block.is_horizontal
                                    else (position[0], position[1] + step))
                        is_free = all(1 <= col <= size and 1 <= row <= size and (col, row) not in taken_cells
                                      for col, row in solve.get_cells(block, position))
                        positions = solution[-1][:index] + (position,) + solution[-1][index + 1:]
                        if is_free and positions not in seen:
                            next_solutions.append(solution + [positions])
        seen.update(solution[-1] for solution in next_solutions)
        solutions = next_solutions
    return finished or None


def measure_with_checker(grid_rows: list[str], solutions: list[list[tuple]]) -> tuple[int, int, int, int]:
    """Fewest counterintuitive, exit-blocking and special-back moves and most blocks moved once, per solution."""
    size = len(grid_rows)
    blocks, _ = solve.read_blocks(grid_rows)
    special_i = next(index for index, block in enumerate(blocks) if block.is_special)
    axis = 0 if blocks[special_i].is_horizontal else 1

    def is_on_exit_path(positions: tuple, index: int) -> bool:
        special_position = positions[special_i]
        path_starts = range(special_position[axis] + blocks[special_i].length, size + 1)
        path_cells = {(start, special_position[1]) if axis == 0 else (special_position[0], start)
                      for start in path_starts}
        return not path_cells.isdisjoint(solve.get_cells(blocks[index], positions[index]))

    counts_per_solution = []
    for solution in solutions:
        n_exit_blocking_moves = 0
        n_special_back_moves = 0
        moved_indexes = []
        for before, after in zip(solution, solution[1:]):
            index = next(i for i in range(len(blocks)) if before[i] != after[i])
            moved_indexes.append(index)
            if index == special_i:
                n_special_back_moves += after[index][axis] < before[index][axis]
            else:
                n_exit_blocking_moves += is_on_exit_path(after, index) and not is_on_exit_path(before, index)
        n_blocks_moved_once = sum(1 for index in set(moved_indexes)
                                  if index != special_i and moved_indexes.count(index) == 1)
        counts_per_solution.append((n_exit_blocking_moves + n_special_back_moves, n_exit_blocking_moves,
                                    n_special_back_moves, n_blocks_moved_once))
    columns = list(zip(*counts_per_solution))
    return min(columns[0]), min(columns[1]), min(columns[2]), max(columns[3])


def make_random_grid(rng: random.Random, size: int, n_blocks: int) -> list[str]:
    layout = generate_puzzles.make_start_layout(rng, size)
    for _ in range(n_blocks):
        layout = generate_puzzles.add_random_block(rng, size, layout) or layout
    board, state = cluster_analysis.make_board(size, layout)
    return cluster_analysis.to_grid_rows(board, state)


class TestClusterAnalysis(unittest.TestCase):
    def test_moves_match_checker_on_puzzles(self):
        puzzles = solve.read_puzzles(PUZZLES_PATH)
        with ProcessPoolExecutor() as executor:  # one process per CPU core
            results = executor.map(get_all_moves, [grid_rows for _, _, grid_rows in puzzles])
            for (_, name, _), (expected, solved_moves, explored_moves) in zip(puzzles, results):
                self.assertEqual(solved_moves, expected, name)
                self.assertEqual(explored_moves, expected, name)

    def test_moves_match_checker_on_random_boards(self):
        rng = random.Random(1)
        n_checked = 0
        board_i = 0
        while n_checked < 150:
            size = 5 + board_i % 3
            board_i += 1
            grid_rows = make_random_grid(rng, size, rng.randint(size, 2 * size))
            board, state = cluster_analysis.from_grid_rows(grid_rows)
            cluster = cluster_analysis.explore(board, state, max_states=5_000)  # big clusters: slow checker
            if cluster is not None:
                n_checked += 1
                expected = solve_with_checker(grid_rows)
                self.assertEqual(cluster_analysis.solve_moves(board, state), expected, grid_rows)
                self.assertEqual(cluster.start_moves, expected, grid_rows)

    def test_grid_round_trip(self):
        grid_rows = ["aa..b.", "....b.", ".$$.c.", "....c.", "dd..c.", "fff..."]
        board, state = cluster_analysis.from_grid_rows(grid_rows)
        self.assertEqual(cluster_analysis.to_grid_rows(board, state),
                         ["aa..b.", "....b.", ".$$.c.", "....c.", "dd..c.", "eee..."])

    def test_fully_unsolved_has_the_cluster_maximum(self):
        rng = random.Random(2)
        n_checked = 0
        while n_checked < 5:
            board, state = cluster_analysis.from_grid_rows(make_random_grid(rng, 5, 5))
            cluster = cluster_analysis.explore(board, state, is_keeping_states=True)
            if cluster.moves is not None:
                n_checked += 1
                self.assertEqual(cluster.moves, max(cluster.distances))
                self.assertEqual(cluster_analysis.solve_moves(board, cluster.puzzle_state), cluster.moves)
                for state_i in rng.sample(range(cluster.n_states), min(20, cluster.n_states)):
                    grid_rows = cluster_analysis.to_grid_rows(board, cluster.states[state_i])
                    self.assertEqual(cluster.distances[state_i], solve_with_checker(grid_rows))
                # the same cluster explored from its puzzle gives the same puzzle
                again = cluster_analysis.explore(board, cluster.puzzle_state)
                self.assertEqual(again.puzzle_state, cluster.puzzle_state)

    def test_unsolvable(self):
        board, state = cluster_analysis.from_grid_rows(["..a..", "..a..", "$$a..", "..b..", "..b.."])
        self.assertIsNone(cluster_analysis.solve_moves(board, state))
        self.assertIsNone(cluster_analysis.explore(board, state).moves)

    def test_too_big(self):
        board, state = cluster_analysis.from_grid_rows(["a....", "a....", "$$...", ".....", "....."])
        self.assertIsNone(cluster_analysis.explore(board, state, max_states=3))

    def test_full_line(self):
        full_row = ["aa...", "...b.", "$$.b.", ".....", "ccddd"]
        self.assertTrue(cluster_analysis.has_full_line(*cluster_analysis.from_grid_rows(full_row)))
        full_col = ["....a", "....a", "$$..a", "....b", "....b"]
        self.assertTrue(cluster_analysis.has_full_line(*cluster_analysis.from_grid_rows(full_col)))
        open_row = ["aa...", "...b.", "$$.b.", ".....", "cc.dd"]
        self.assertFalse(cluster_analysis.has_full_line(*cluster_analysis.from_grid_rows(open_row)))

    def test_block_in_special_lane(self):
        board, _ = cluster_analysis.from_grid_rows(["aa...", ".....", "$$.bb", ".....", "....."])
        self.assertTrue(cluster_analysis.has_block_in_special_lane(board))
        board, _ = cluster_analysis.from_grid_rows(["aa...", ".....", "$$...", ".....", "....."])
        self.assertFalse(cluster_analysis.has_block_in_special_lane(board))

    def test_irrelevant_blocks_and_minimal(self):
        # a blocks the exit (a down 1, $ out: 2 moves); b is parked and never matters
        grid_rows = ["......", "......", "$$.a..", "...a..", "......", "bb...."]
        board, state = cluster_analysis.from_grid_rows(grid_rows)
        self.assertEqual(cluster_analysis.solve_moves(board, state), 2)
        irrelevant_block_is = cluster_analysis.find_irrelevant_blocks(board, state, 2)
        self.assertEqual([board.blocks[block_i].lane for block_i in irrelevant_block_is], [5])
        minimal_board, minimal_cluster = cluster_analysis.make_minimal(board, cluster_analysis.explore(board, state),
                                                                       None)
        self.assertEqual(len(minimal_board.blocks), 2)
        self.assertEqual(cluster_analysis.find_irrelevant_blocks(minimal_board, minimal_cluster.puzzle_state,
                                                                 minimal_cluster.moves), [])

    def check_interest(self, grid_rows: list[str], interest: cluster_analysis.Interest, solutions: list) -> None:
        self.assertEqual((interest.n_counterintuitive_moves, interest.n_exit_blocking_moves,
                          interest.n_special_back_moves, interest.n_blocks_moved_once),
                         measure_with_checker(grid_rows, solutions), grid_rows)

    def test_interest_matches_checker_on_puzzles(self):
        # pool puzzles with few shortest solutions, so that the checker can list them all
        for grid, n_exit_blocking_moves, n_special_back_moves in (
                ("aaaab./c..$b./cd.$e./cd..e./cdffe./cdggg.", 0, 0),
                ("$....a/$....a/bbbcca/....../dddd../.eeeee", 1, 0),
                ("..a.../b.accc/b..d.e/b$$d.e/...d../......", 0, 1),
                ("aaabcd/..ebcd/..efff/$$e.../....../ggg...", 3, 0),
                (".aaaaa/.....$/bbbbb$/c..dee/c..d../cfffgg", 1, 1),
                ("a$$.b./a.c.b./a.c.dd/eeeffg/.....g/.....g", 2, 1)):
            interest = puzzle_pool.measure_grid(grid)
            self.assertEqual((interest.n_exit_blocking_moves, interest.n_special_back_moves),
                             (n_exit_blocking_moves, n_special_back_moves), grid)
            self.check_interest(grid.split("/"), interest, get_shortest_solutions(grid.split("/"), max_solutions=3_000))

    def test_interest_matches_checker_on_random_boards(self):
        rng = random.Random(3)
        n_checked = 0
        while n_checked < 30:
            size = rng.choice((5, 6))
            board, state = cluster_analysis.from_grid_rows(make_random_grid(rng, size, rng.randint(size, 2 * size)))
            cluster = cluster_analysis.explore(board, state, max_states=3_000, is_keeping_states=True)
            if cluster is not None and cluster.moves is not None and cluster.moves >= 4:
                grid_rows = cluster_analysis.to_grid_rows(board, cluster.puzzle_state)
                solutions = get_shortest_solutions(grid_rows, max_solutions=3_000)
                if solutions is not None:
                    n_checked += 1
                    self.assertEqual(len(solutions[0]), cluster.moves, grid_rows)
                    self.check_interest(grid_rows, cluster_analysis.measure_interest(board, cluster), solutions)

    def test_is_interesting(self):
        chain = "..aabb/.....c/.....c/..dd.e/...fge/$$.fge"  # 8 moves: a, b, c, d, e, f, g once each, $ out
        interest = puzzle_pool.measure_grid(chain)
        self.assertEqual((interest.n_counterintuitive_moves, interest.n_blocks_moved_once), (0, 7))
        self.assertFalse(cluster_analysis.is_interesting(8, interest))
        for moves, n_counterintuitive_moves, n_blocks_moved_once, expected in (
                (8, 1, 4, True), (8, 1, 5, False), (8, 0, 4, False), (12, 1, 4, True), (12, 1, 5, False),
                (12, 1, None, False)):
            interest = cluster_analysis.Interest(n_counterintuitive_moves, 0, 0, 1, n_blocks_moved_once)
            self.assertEqual(cluster_analysis.is_interesting(moves, interest), expected)


class TestPuzzlePool(unittest.TestCase):
    def test_entry_round_trip(self):
        entry = PoolEntry(34, 2332, 9, 1, "aa.../...../$$.../...../.....")
        self.assertEqual(puzzle_pool.parse_entry(puzzle_pool.format_entry(entry)), entry)
        self.assertEqual(entry.size, 5)

    def test_puzzle_text_is_read_by_checker(self):
        entry = PoolEntry(2, 10, 2, 0, "...../..a../$$a../...../.....")
        with tempfile.TemporaryDirectory() as dir_name:
            path = Path(dir_name) / "puzzles.lua"
            path.write_text("pzl_txts = {\n" + puzzle_pool.format_puzzle_text(entry, "vega") + "\n}\n")
            self.assertEqual(solve.read_puzzles(path), [(2, "vega", entry.grid.split("/"))])
            self.assertEqual(puzzle_pool.read_used_names(path), {"vega"})

    def test_star_names_are_valid(self):
        names = puzzle_pool.read_star_names()
        self.assertGreaterEqual(len(names), 255)
        self.assertEqual(len(set(names)), len(names))
        self.assertTrue(all(solve.is_valid_name(name) and len(name) >= 4 for name in names))

    def test_pick_names(self):
        star_names = puzzle_pool.read_star_names()
        used_names = set(star_names[:10])
        names = puzzle_pool.pick_names(20, used_names, random.Random(1))
        self.assertEqual(len(set(names)), 20)
        self.assertFalse(used_names & set(names))
        self.assertEqual(puzzle_pool.pick_names(20, used_names, random.Random(1)), names)
        with self.assertRaises(SystemExit):
            puzzle_pool.pick_names(len(star_names) - 9, used_names, random.Random(1))

    def test_parse_counts(self):
        self.assertEqual(puzzle_pool.parse_counts("5-7:2,9:3"), {5: 2, 6: 2, 7: 2, 9: 3})

    def test_select(self):
        entries = [PoolEntry(5, 1, 2, 0, "...../..a../$$a../...../....."),
                   PoolEntry(5, 1, 2, 0, "....../...a../$$.a../....../....../......"),
                   PoolEntry(5, 1, 2, 1, "....../...a../$$.a../...a../....../......"),
                   PoolEntry(6, 1, 2, 0, "......./....a../$$..a../......./......./......./.......")]
        selection = puzzle_pool.select_entries(entries, {5: 2, 6: 2, 7: 1}, [5, 6, 7], 0, random.Random(1))
        self.assertEqual(sorted((pick.moves, pick.size) for pick in selection.picks), [(5, 5), (5, 6), (6, 7)])
        self.assertEqual(selection.n_missing_by_moves, {6: 1, 7: 1})
        selection = puzzle_pool.select_entries(entries, {5: 3}, [5, 6, 7], 1, random.Random(1))
        self.assertEqual(len(selection.picks), 3)
        selection = puzzle_pool.select_entries(entries, {5: 3}, [5, 6, 7], 1, random.Random(1), min_blocks=3)
        self.assertEqual(selection.picks, [])

    def test_symmetry_key(self):
        grid = "....../...a../$$.a../....../....../......"
        mirrored = "....../....../....../$$.a../...a../......"
        transposed = "..$.../..$.../....../.aa.../....../......"
        other = "....../...a../$$.a../...a../....../......"
        key = puzzle_pool.get_symmetry_key(grid)
        self.assertEqual(puzzle_pool.get_symmetry_key(mirrored), key)
        self.assertEqual(puzzle_pool.get_symmetry_key(transposed), key)
        self.assertNotEqual(puzzle_pool.get_symmetry_key(other), key)

    def test_select_skips_twins(self):
        entries = [PoolEntry(5, 1, 2, 0, "....../...a../$$.a../....../....../......"),
                   PoolEntry(5, 1, 2, 0, "....../....../....../$$.a../...a../......")]
        selection = puzzle_pool.select_entries(entries, {5: 2}, [6], 0, random.Random(1))
        self.assertEqual(len(selection.picks), 1)
        self.assertEqual(selection.n_missing_by_moves, {5: 1})
        self.assertEqual(selection.n_twins_skipped, 1)

    def test_select_balances_orientation(self):
        horizontal_grids = ["....../...a../$$.a../....../....../......",
                            "....../...a../$$.a../...a../....../......"]
        vertical_grids = ["$...../$...../....../aa..../....../......",
                          "$...../$...../....../aaa.../....../......"]
        entries = [PoolEntry(5, 1, 2, 0, grid) for grid in horizontal_grids + vertical_grids]
        for seed in range(5):
            picks = puzzle_pool.select_entries(entries, {5: 2}, [6], 0, random.Random(seed)).picks
            self.assertEqual(sorted(puzzle_pool.is_horizontal_special(pick.grid) for pick in picks), [False, True])

    def test_distance(self):
        grid = "....../...a../$$.a../....../....../......"
        mirrored = "....../....../....../$$.a../...a../......"
        moved = "....../....../$$.a../...a../....../......"  # block a one cell down: 3 cells differ
        longer = "....../...a../$$.a../...a../....../......"
        masks = puzzle_pool.get_cell_masks(grid.split("/"))
        self.assertEqual(puzzle_pool.get_distance(masks, masks), 0)
        self.assertEqual(min(puzzle_pool.get_distance(masks, variant_masks)
                             for variant_masks in puzzle_pool.get_variant_masks(mirrored)), 0)
        self.assertEqual(puzzle_pool.get_distance(masks, puzzle_pool.get_cell_masks(moved.split("/"))), 3)
        self.assertEqual(puzzle_pool.get_distance(masks, puzzle_pool.get_cell_masks(longer.split("/"))), 1)
        two_blocks = "....../aabb../$$..../....../....../......"
        one_block = "....../aaaa../$$..../....../....../......"
        self.assertEqual(puzzle_pool.get_distance(puzzle_pool.get_cell_masks(two_blocks.split("/")),
                                                  puzzle_pool.get_cell_masks(one_block.split("/"))), 1)

    def test_interest_round_trip(self):
        grid = "....../...a../$$.a../....../....../......"
        for interest in (cluster_analysis.Interest(2, 1, 0, 3, 4), cluster_analysis.Interest(2, 1, 0, 3, None)):
            self.assertEqual(puzzle_pool.parse_interest(puzzle_pool.format_interest(grid, interest)), (grid, interest))

    def test_symmetric_distance_is_the_same_both_ways(self):
        rng = random.Random(4)
        variant_masks_list = [puzzle_pool.get_variant_masks("/".join(make_random_grid(rng, 6, 9))) for _ in range(20)]
        for variant_masks in variant_masks_list:
            for other_variant_masks in variant_masks_list:
                self.assertEqual(puzzle_pool.get_symmetric_distance(variant_masks, other_variant_masks),
                                 puzzle_pool.get_symmetric_distance(other_variant_masks, variant_masks))

    def test_select_takes_only_interesting(self):
        chain = "..aabb/.....c/.....c/..dd.e/...fge/$$.fge"  # 8 moves
        entries = [PoolEntry(8, 1, 8, 0, chain)]
        for interests, n_picks in ((None, 1), ({chain: puzzle_pool.measure_grid(chain)}, 0)):
            selection = puzzle_pool.select_entries(entries, {8: 1}, [6], 0, random.Random(1), interests=interests)
            self.assertEqual(len(selection.picks), n_picks)

    def test_select_balances_profiles(self):
        first = "....../...a../$$.a../....../....../......"
        same_profile = "....cc/bb.a../$$.a../...a../....../dd...."  # farther from first, but the same profile
        other_profile = "....../...ab./$$.ab./....../....../......"  # two blocks on the exit path
        entries = [PoolEntry(9, 1, 2, 0, first), PoolEntry(8, 1, 4, 0, same_profile),
                   PoolEntry(8, 1, 3, 0, other_profile)]
        interests = {grid: cluster_analysis.Interest(1, 1, 0, n_blocks_on_exit_path, 0)
                     for grid, n_blocks_on_exit_path in ((first, 1), (same_profile, 1), (other_profile, 2))}
        for expected, given_interests in ((other_profile, interests), (same_profile, None)):
            picks = puzzle_pool.select_entries(entries, {9: 1, 8: 1}, [6], 0, random.Random(1),
                                               interests=given_interests).picks
            self.assertEqual([pick.grid for pick in picks], [expected, first])

    def test_select_min_distance(self):
        first = "....../...a../$$.a../....../....../......"
        near = "....../...a../$$.a../...a../....../......"  # 1 cell differs from first
        entries = [PoolEntry(6, 1, 2, 0, first), PoolEntry(5, 1, 2, 0, near)]
        for min_distance, n_picks in ((1, 2), (2, 1)):
            selection = puzzle_pool.select_entries(entries, {6: 1, 5: 1}, [6], 0, random.Random(1),
                                                   min_distance=min_distance)
            self.assertEqual(len(selection.picks), n_picks)
            self.assertEqual(selection.n_near_skipped, 2 - n_picks)

    def test_select_prefers_the_farther_candidate(self):
        first = "....../...a../$$.a../....../....../......"
        near = "....../...a../$$.a../...a../....../......"  # 1 cell differs from first
        far = "aa..b./....b./$$..../c...../c..ddd/......"
        entries = [PoolEntry(6, 1, 2, 0, first), PoolEntry(5, 1, 2, 0, near), PoolEntry(5, 1, 5, 0, far)]
        for seed in range(5):
            picks = puzzle_pool.select_entries(entries, {6: 1, 5: 1}, [6], 0, random.Random(seed)).picks
            self.assertEqual([pick.grid for pick in picks], [far, first])


if __name__ == "__main__":
    unittest.main()
