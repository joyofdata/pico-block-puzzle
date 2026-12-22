#!/usr/bin/env python3
"""Tests of the puzzle generation toolset. tools/solve.py (an independent, slower solver) checks the fast model.

usage: python3 tools/test_puzzle_generation.py
"""

import random
import tempfile
import unittest
from pathlib import Path

import cluster_analysis
import generate_puzzles
import puzzle_pool
import solve
from puzzle_pool import PoolEntry

PUZZLES_PATH = Path(__file__).resolve().parent.parent / "src" / "puzzles.lua"


def solve_with_checker(grid_rows: list[str]) -> int | None:
    blocks, positions = solve.read_blocks(grid_rows)
    moves = solve.solve(len(grid_rows), blocks, positions)
    return None if moves is None else len(moves)


def make_random_grid(rng: random.Random, size: int, n_blocks: int) -> list[str]:
    layout = generate_puzzles.make_start_layout(rng, size)
    for _ in range(n_blocks):
        layout = generate_puzzles.add_random_block(rng, size, layout) or layout
    board, state = cluster_analysis.make_board(size, layout)
    return cluster_analysis.to_grid_rows(board, state)


class TestClusterAnalysis(unittest.TestCase):
    def test_moves_match_checker_on_puzzles(self):
        for _, _, grid_rows in solve.read_puzzles(PUZZLES_PATH):
            board, state = cluster_analysis.from_grid_rows(grid_rows)
            self.assertEqual(cluster_analysis.solve_moves(board, state), solve_with_checker(grid_rows))
            self.assertEqual(cluster_analysis.explore(board, state).start_moves, solve_with_checker(grid_rows))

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


class TestPuzzlePool(unittest.TestCase):
    def test_entry_round_trip(self):
        entry = PoolEntry(34, 2332, 9, 1, "aa.../...../$$.../...../.....")
        self.assertEqual(puzzle_pool.parse_entry(puzzle_pool.format_entry(entry)), entry)
        self.assertEqual(entry.size, 5)

    def test_puzzle_text_is_read_by_checker(self):
        entry = PoolEntry(2, 10, 2, 0, "...../..a../$$a../...../.....")
        with tempfile.TemporaryDirectory() as dir_name:
            path = Path(dir_name) / "puzzles.lua"
            path.write_text("puzzle_texts = {\n" + puzzle_pool.format_puzzle_text(entry, "vega") + "\n}\n")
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
        picks, n_missing_by_moves = puzzle_pool.select_entries(entries, {5: 2, 6: 2, 7: 1}, [5, 6, 7], 0,
                                                               random.Random(1))
        self.assertEqual(sorted((pick.moves, pick.size) for pick in picks), [(5, 5), (5, 6), (6, 7)])
        self.assertEqual(n_missing_by_moves, {6: 1, 7: 1})
        picks, _ = puzzle_pool.select_entries(entries, {5: 3}, [5, 6, 7], 1, random.Random(1))
        self.assertEqual(len(picks), 3)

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
        picks, n_missing_by_moves = puzzle_pool.select_entries(entries, {5: 2}, [6], 0, random.Random(1))
        self.assertEqual(len(picks), 1)
        self.assertEqual(n_missing_by_moves, {5: 1})

    def test_select_balances_orientation(self):
        horizontal_grids = ["....../...a../$$.a../....../....../......",
                            "....../...a../$$.a../...a../....../......"]
        vertical_grids = ["$...../$...../....../aa..../....../......",
                          "$...../$...../....../aaa.../....../......"]
        entries = [PoolEntry(5, 1, 2, 0, grid) for grid in horizontal_grids + vertical_grids]
        for seed in range(5):
            picks, _ = puzzle_pool.select_entries(entries, {5: 2}, [6], 0, random.Random(seed))
            self.assertEqual(sorted(puzzle_pool.is_horizontal_special(pick.grid) for pick in picks), [False, True])


if __name__ == "__main__":
    unittest.main()
