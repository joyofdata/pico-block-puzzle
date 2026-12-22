#!/usr/bin/env python3
# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""Finds the minimum number of moves of each puzzle and one solution with that many moves.

A move ("slide") = any number of single-cell steps of one block in one direction. The special block's final slide off
the board through the exit counts as a move. The search is breadth-first over block positions, so the first solution
found has the fewest moves.

Each puzzle text starts with a header line `<stored minimum> <name>` (src/puzzles.lua); --check compares the minimum
with the computed one, checks the names (1..8 letters a-z, unique) and exits with code 1 on any error.

usage: solve.py [--check] <puzzle file>   (src/puzzles.lua, or a text file with only the puzzle texts)
"""

import re
import sys
from collections import deque
from concurrent.futures import ProcessPoolExecutor
from dataclasses import dataclass
from pathlib import Path

EMPTY_CHAR = "."
SPECIAL_CHAR = "$"


@dataclass(frozen=True)
class Block:
    char: str
    is_horizontal: bool
    length: int

    @property
    def is_special(self) -> bool:
        return self.char == SPECIAL_CHAR


Position = tuple[int, int]  # (col, row) of a block's top-left cell, 1-based as in the cart


def read_puzzles(path: Path) -> list[tuple[int | None, str | None, list[str]]]:
    """Returns each puzzle's stored minimum (None if the header's first word isn't a number), name (None if the header
    has no second word) and grid rows: one puzzle per [[...]] string (src/puzzles.lua). A file without [[ holds only
    puzzle texts, separated by empty lines."""
    text = re.sub(r"^\s*--.*$", "", path.read_text(encoding="utf-8"), flags=re.MULTILINE)  # drop comment lines
    puzzle_texts = re.findall(r"\[\[(.*?)\]\]", text, re.DOTALL) or re.split(r"\n\s*\n", text)
    puzzles = []
    for puzzle_text in puzzle_texts:
        text_lines = [text_line.strip() for text_line in puzzle_text.split("\n") if text_line.strip() != ""]
        if text_lines:
            words = text_lines[0].split()
            stored_min = int(words[0]) if words[0].isdigit() else None
            name = words[1] if len(words) > 1 else None
            puzzles.append((stored_min, name, text_lines[1:]))
    return puzzles


def is_valid_name(name: str | None) -> bool:
    """1..8 letters a-z (as src/puzzle.lua checks)."""
    return name is not None and re.fullmatch(r"[a-z]{1,8}", name) is not None


def read_blocks(grid_rows: list[str]) -> tuple[list[Block], tuple[Position, ...]]:
    """Turns each character into one block, in reading order of its top-left cell (as src/puzzle.lua does)."""
    cells_by_char: dict[str, list[Position]] = {}
    for row, grid_row in enumerate(grid_rows, start=1):
        for col, char in enumerate(grid_row, start=1):
            if char != EMPTY_CHAR:
                cells_by_char.setdefault(char, []).append((col, row))
    blocks = []
    positions = []
    for char, cells in cells_by_char.items():
        is_horizontal = len(cells) == 1 or cells[1][1] == cells[0][1]
        blocks.append(Block(char, is_horizontal, len(cells)))
        positions.append(cells[0])
    return blocks, tuple(positions)


def get_cells(block: Block, position: Position) -> list[Position]:
    col, row = position
    if block.is_horizontal:
        return [(col + i, row) for i in range(block.length)]
    return [(col, row + i) for i in range(block.length)]


def get_taken_cells(blocks: list[Block], positions: tuple[Position, ...], skipped_index: int) -> set[Position]:
    """Cells taken by all blocks except the one at skipped_index."""
    taken_cells = set()
    for index, block in enumerate(blocks):
        if index != skipped_index:
            taken_cells.update(get_cells(block, positions[index]))
    return taken_cells


def can_exit(size: int, block: Block, position: Position, taken_cells: set[Position]) -> bool:
    """True when the path from the special block to the exit (right side or bottom side) is free."""
    col, row = position
    if block.is_horizontal:
        return all((path_col, row) not in taken_cells for path_col in range(col + block.length, size + 1))
    return all((col, path_row) not in taken_cells for path_row in range(row + block.length, size + 1))


def describe_move(block: Block, distance: int) -> str:
    if block.is_horizontal:
        direction = "right" if distance > 0 else "left"
    else:
        direction = "down" if distance > 0 else "up"
    return f"{block.char} {direction} {abs(distance)}"


def solve(size: int, blocks: list[Block], start_positions: tuple[Position, ...]) -> list[str] | None:
    """Returns the moves of a shortest solution, or None when the puzzle can't be solved."""
    # positions -> (previous positions, move that led here); None for the start
    parents: dict[tuple[Position, ...], tuple[tuple[Position, ...], str] | None] = {start_positions: None}
    queue = deque([start_positions])
    while queue:
        positions = queue.popleft()
        for index, block in enumerate(blocks):
            taken_cells = get_taken_cells(blocks, positions, index)
            col, row = positions[index]
            if block.is_special and can_exit(size, block, positions[index], taken_cells):
                return get_moves(parents, positions) + [f"{SPECIAL_CHAR} out"]
            for step in (-1, 1):
                distance = step
                while True:
                    if block.is_horizontal:
                        new_position = (col + distance, row)
                    else:
                        new_position = (col, row + distance)
                    new_cells = get_cells(block, new_position)
                    is_free = all(1 <= cell[0] <= size and 1 <= cell[1] <= size and cell not in taken_cells
                                  for cell in new_cells)
                    if not is_free:
                        break
                    new_positions = positions[:index] + (new_position,) + positions[index + 1 :]
                    if new_positions not in parents:
                        parents[new_positions] = (positions, describe_move(block, distance))
                        queue.append(new_positions)
                    distance += step
    return None


def get_moves(parents: dict, positions: tuple[Position, ...]) -> list[str]:
    """Follows the parents back to the start and returns the moves in playing order."""
    moves = []
    while parents[positions] is not None:
        positions, move = parents[positions]
        moves.append(move)
    return moves[::-1]


def solve_grid(grid_rows: list[str]) -> list[str] | None:
    blocks, start_positions = read_blocks(grid_rows)
    return solve(len(grid_rows), blocks, start_positions)


def main() -> None:
    args = sys.argv[1:]
    is_check = args[:1] == ["--check"]
    if is_check:
        args = args[1:]
    if len(args) != 1:
        sys.exit(__doc__)
    puzzles = read_puzzles(Path(args[0]))
    n_errors = 0
    names = set()
    with ProcessPoolExecutor() as executor:  # one process per CPU core
        solutions = list(executor.map(solve_grid, [grid_rows for _, _, grid_rows in puzzles]))
    for puzzle_number, ((stored_min, name, grid_rows), moves) in enumerate(zip(puzzles, solutions), start=1):
        size = len(grid_rows)
        computed_min = None if moves is None else len(moves)
        label = f"puzzle {puzzle_number} ({name})"
        if is_check:
            if stored_min != computed_min:
                n_errors += 1
                print(f"{label}: stored minimum {stored_min}, computed {computed_min}")
            if not is_valid_name(name):
                n_errors += 1
                print(f"{label}: name is not 1..8 letters a-z")
            elif name in names:
                n_errors += 1
                print(f"{label}: name used before")
            names.add(name)
        elif moves is None:
            print(f"{label} {size}x{size}: no solution")
        else:
            print(f"{label} {size}x{size}: {len(moves)} moves: {', '.join(moves)}")
    if is_check:
        if n_errors > 0:
            sys.exit(1)
        else:
            print(f"minimums and names: all {len(puzzles)} correct")


if __name__ == "__main__":
    main()
