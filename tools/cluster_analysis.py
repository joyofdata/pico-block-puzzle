# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""Cluster analysis of sliding-block puzzles: the fast model behind tools/generate_puzzles.py.

A cluster is the set of all positions that can be reached from each other (every slide can be undone). The analysis
gives each position its distance to the solution in moves, counted as tools/solve.py counts them (the special block's
final slide off the board is a move), and finds the fully unsolved position: the one farthest from any solution,
which becomes the puzzle (after M. Fogleman's research).

A block never leaves its lane (the row of a horizontal block, the column of a vertical one), so a position is just
each block's offset in its lane. A position is encoded as one int (3 bits per block), the taken cells as an int
bitmask: both are fast to hash and compare in Python. tools/solve.py is the slow, independent checker.
"""

from collections import deque
from dataclasses import dataclass
from functools import lru_cache

EMPTY_CHAR = "."
SPECIAL_CHAR = "$"
BLOCK_CHARS = "abcdefghijklmnopqrstuvwxyz"
OFFSET_BITS = 3  # offsets 0..7: enough for boards up to 8x8
OFFSET_MASK = (1 << OFFSET_BITS) - 1
MAX_HISTORIES = 40_000  # measure_interest gives up counting the blocks moved once beyond this


@dataclass(frozen=True)
class Block:
    is_horizontal: bool
    lane: int  # row of a horizontal block, column of a vertical one (0-based)
    length: int
    is_special: bool = False


@dataclass(frozen=True)
class Board:
    """The blocks without their offsets. Order: special block first, then by orientation, lane and offset."""

    size: int
    blocks: tuple[Block, ...]


@dataclass
class Cluster:
    n_states: int  # positions in the cluster
    moves: int | None  # moves of the fully unsolved position; None: unsolvable
    puzzle_state: int | None  # the fully unsolved position (ties: the smallest state)
    start_moves: int | None  # moves of the position the exploration started from
    states: list[int] | None = None  # only with is_keeping_states
    distances: list[int] | None = None  # moves per state, same order; only with is_keeping_states


@dataclass(frozen=True)
class Interest:
    """How a puzzle plays, over all its shortest solutions (measure_interest). A counterintuitive move puts a block onto
    the exit path (the cells between the special block and the exit) or moves the special block away from the exit."""

    n_counterintuitive_moves: int  # fewest
    n_exit_blocking_moves: int  # fewest moves that put a block onto the exit path
    n_special_back_moves: int  # fewest moves of the special block away from the exit
    n_blocks_on_exit_path: int  # at the start
    n_blocks_moved_once: int | None  # most blocks, without the special one, moved exactly once; None: too many to count


def get_cells(size: int, block: Block, offset: int) -> list[int]:
    """Cell indexes (row * size + col) taken by the block at the offset."""
    if block.is_horizontal:
        return [block.lane * size + offset + i for i in range(block.length)]
    else:
        return [(offset + i) * size + block.lane for i in range(block.length)]


def make_board(size: int, placed_blocks: list[tuple[Block, int]]) -> tuple[Board, int]:
    """Sorts (block, offset) pairs into the canonical block order and returns the board and the encoded state.
    Blocks in one lane can't pass each other, so the order is the same for every position of a cluster."""
    ordered = sorted(placed_blocks, key=lambda pair: (not pair[0].is_special, not pair[0].is_horizontal,
                                                      pair[0].lane, pair[1]))
    board = Board(size, tuple(block for block, _ in ordered))
    return board, encode_state([offset for _, offset in ordered])


def encode_state(offsets: list[int]) -> int:
    state = 0
    for block_i, offset in enumerate(offsets):
        state |= offset << (block_i * OFFSET_BITS)
    return state


def decode_state(board: Board, state: int) -> list[int]:
    return [(state >> (block_i * OFFSET_BITS)) & OFFSET_MASK for block_i in range(len(board.blocks))]


@lru_cache(maxsize=4096)
def get_masks(board: Board) -> tuple[tuple[tuple[int, ...], ...], tuple[int, ...]]:
    """Per block: the cell bitmask for each possible offset. Per offset of the special block: the bitmask of its path
    to the exit (right side or bottom side)."""
    block_masks = []
    for block in board.blocks:
        offset_masks = []
        for offset in range(board.size - block.length + 1):
            offset_masks.append(sum(1 << cell for cell in get_cells(board.size, block, offset)))
        block_masks.append(tuple(offset_masks))
    special = board.blocks[0]
    exit_masks = []
    for offset in range(board.size - special.length + 1):
        path_offsets = range(offset + special.length, board.size)
        path_cells = [get_cells(board.size, Block(special.is_horizontal, special.lane, 1), path_offset)[0]
                      for path_offset in path_offsets]
        exit_masks.append(sum(1 << cell for cell in path_cells))
    return tuple(block_masks), tuple(exit_masks)


def expand(state: int, block_masks: tuple, exit_masks: tuple) -> tuple[bool, list[int]]:
    """Returns whether the special block can slide out (1 move left) and all positions one slide away."""
    taken = 0
    offsets = []
    rest = state
    for offset_masks in block_masks:
        offset = rest & OFFSET_MASK
        rest >>= OFFSET_BITS
        offsets.append(offset)
        taken |= offset_masks[offset]
    is_exit_free = not (taken & exit_masks[offsets[0]])
    neighbours = []
    shift = 0
    for offset_masks, offset in zip(block_masks, offsets):
        taken_by_others = taken ^ offset_masks[offset]
        base = state - (offset << shift)
        new_offset = offset - 1
        while new_offset >= 0 and not (offset_masks[new_offset] & taken_by_others):
            neighbours.append(base + (new_offset << shift))
            new_offset -= 1
        new_offset = offset + 1
        while new_offset < len(offset_masks) and not (offset_masks[new_offset] & taken_by_others):
            neighbours.append(base + (new_offset << shift))
            new_offset += 1
        shift += OFFSET_BITS
    return is_exit_free, neighbours


def explore(board: Board, start_state: int, max_states: int | None = None,
            is_keeping_states: bool = False) -> Cluster | None:
    """Explores the whole cluster of start_state. Returns None when it has more than max_states positions."""
    block_masks, exit_masks = get_masks(board)
    index_by_state = {start_state: 0}
    states = [start_state]
    neighbour_indexes = []
    exit_free_indexes = []
    state_i = 0
    is_too_big = False
    while state_i < len(states) and not is_too_big:
        is_exit_free, neighbours = expand(states[state_i], block_masks, exit_masks)
        if is_exit_free:
            exit_free_indexes.append(state_i)
        indexes = []
        for neighbour in neighbours:
            neighbour_i = index_by_state.get(neighbour)
            if neighbour_i is None:
                neighbour_i = len(states)
                index_by_state[neighbour] = neighbour_i
                states.append(neighbour)
            indexes.append(neighbour_i)
        neighbour_indexes.append(indexes)
        state_i += 1
        is_too_big = max_states is not None and len(states) > max_states
    if is_too_big:
        return None
    elif not exit_free_indexes:
        return Cluster(len(states), None, None, None)
    else:
        # multi-source BFS backwards from all exit-free positions (1 move left); slides are reversible
        distances = [0] * len(states)
        queue = deque(exit_free_indexes)
        for state_i in exit_free_indexes:
            distances[state_i] = 1
        while queue:
            state_i = queue.popleft()
            for neighbour_i in neighbour_indexes[state_i]:
                if distances[neighbour_i] == 0:
                    distances[neighbour_i] = distances[state_i] + 1
                    queue.append(neighbour_i)
        moves = max(distances)
        puzzle_state = min(state for state, distance in zip(states, distances) if distance == moves)
        cluster = Cluster(len(states), moves, puzzle_state, distances[0])
        if is_keeping_states:
            cluster.states = states
            cluster.distances = distances
        return cluster


def get_exit_path_blocks(board: Board, state: int) -> int:
    """Bit mask of the blocks (bit = block index) on the special block's path to the exit."""
    block_masks, exit_masks = get_masks(board)
    offsets = decode_state(board, state)
    exit_mask = exit_masks[offsets[0]]
    return sum(1 << block_i for block_i in range(1, len(offsets))
               if block_masks[block_i][offsets[block_i]] & exit_mask)


def measure_interest(board: Board, cluster: Cluster) -> Interest:
    """Measures the cluster's puzzle (explore with is_keeping_states). Walks all shortest solutions at once, one move at
    a time: only the positions one move closer to the solution are on a shortest solution."""
    block_masks, exit_masks = get_masks(board)
    distance_by_state = dict(zip(cluster.states, cluster.distances))
    start_state = cluster.puzzle_state
    exit_path_blocks_by_state = {start_state: get_exit_path_blocks(board, start_state)}
    counts_by_state = {start_state: (0, 0, 0)}  # fewest counterintuitive, exit-blocking and special-back moves so far
    histories = {(start_state, 0, 0)}  # position, bit masks of the blocks moved once and more than once so far
    is_counting_histories = True
    for distance in range(cluster.moves - 1, 0, -1):
        next_counts_by_state = {}
        steps_by_state = {}
        for state, counts in counts_by_state.items():
            steps = []
            for neighbour in expand(state, block_masks, exit_masks)[1]:
                if distance_by_state[neighbour] == distance:
                    changed_bits = state ^ neighbour
                    block_i = ((changed_bits & -changed_bits).bit_length() - 1) // OFFSET_BITS
                    if neighbour not in exit_path_blocks_by_state:
                        exit_path_blocks_by_state[neighbour] = get_exit_path_blocks(board, neighbour)
                    is_special_back = block_i == 0 and neighbour & OFFSET_MASK < state & OFFSET_MASK
                    new_blocks = exit_path_blocks_by_state[neighbour] & ~exit_path_blocks_by_state[state]
                    is_exit_blocking = block_i > 0 and new_blocks != 0
                    new_counts = (counts[0] + (is_special_back or is_exit_blocking), counts[1] + is_exit_blocking,
                                  counts[2] + is_special_back)
                    best_counts = next_counts_by_state.get(neighbour, new_counts)
                    next_counts_by_state[neighbour] = tuple(map(min, best_counts, new_counts))
                    steps.append((neighbour, 1 << block_i))
            steps_by_state[state] = steps
        if is_counting_histories:
            next_histories = set()
            for state, once, more in histories:
                for neighbour, block_bit in steps_by_state[state]:
                    if (once | more) & block_bit:
                        next_histories.add((neighbour, once & ~block_bit, more | block_bit))
                    else:
                        next_histories.add((neighbour, once | block_bit, more))
            histories = next_histories
            is_counting_histories = len(histories) <= MAX_HISTORIES
        counts_by_state = next_counts_by_state
    n_blocks_moved_once = None
    if is_counting_histories:
        n_blocks_moved_once = max((once & ~1).bit_count() for _, once, _ in histories)
    fewest_counts = [min(counts) for counts in zip(*counts_by_state.values())]
    return Interest(*fewest_counts, exit_path_blocks_by_state[start_state].bit_count(), n_blocks_moved_once)


def is_interesting(moves: int, interest: Interest) -> bool:
    """True when every shortest solution needs a counterintuitive move and few moves only push a block aside once."""
    min_moves_per_block_moved_once = 2 if moves < 10 else 3
    return (interest.n_counterintuitive_moves >= 1 and interest.n_blocks_moved_once is not None
            and interest.n_blocks_moved_once * min_moves_per_block_moved_once <= moves)


def solve_moves(board: Board, start_state: int) -> int | None:
    """Minimum moves from start_state (BFS that stops at the first solution); None when unsolvable."""
    block_masks, exit_masks = get_masks(board)
    seen = {start_state}
    frontier = [start_state]
    moves = 1
    result = None
    while frontier and result is None:
        next_frontier = []
        for state in frontier:
            is_exit_free, neighbours = expand(state, block_masks, exit_masks)
            if is_exit_free:
                result = moves
                break
            for neighbour in neighbours:
                if neighbour not in seen:
                    seen.add(neighbour)
                    next_frontier.append(neighbour)
        frontier = next_frontier
        moves += 1
    return result


def has_full_line(board: Board, state: int) -> bool:
    """True when a row is full of horizontal blocks or a column full of vertical blocks: such a line never moves and
    splits the board in two."""
    horizontal_cells = set()
    vertical_cells = set()
    for block, offset in zip(board.blocks, decode_state(board, state)):
        cells = horizontal_cells if block.is_horizontal else vertical_cells
        cells.update(get_cells(board.size, block, offset))
    size = board.size
    is_row_full = any(all(row * size + col in horizontal_cells for col in range(size)) for row in range(size))
    is_col_full = any(all(row * size + col in vertical_cells for row in range(size)) for col in range(size))
    return is_row_full or is_col_full


def has_block_in_special_lane(board: Board) -> bool:
    """True when another block shares the special block's lane and orientation: towards the exit it makes the puzzle
    unsolvable, behind the special block it only shortens the lane."""
    special = board.blocks[0]
    return any(block.is_horizontal == special.is_horizontal and block.lane == special.lane
               for block in board.blocks[1:])


def remove_block(board: Board, state: int, block_i: int) -> tuple[Board, int]:
    placed_blocks = [(block, offset) for i, (block, offset) in enumerate(zip(board.blocks, decode_state(board, state)))
                     if i != block_i]
    return make_board(board.size, placed_blocks)


def find_irrelevant_blocks(board: Board, state: int, moves: int) -> list[int]:
    """Indexes of the blocks whose removal doesn't lower the minimum moves (removing a block never raises them)."""
    return [block_i for block_i in range(1, len(board.blocks))
            if solve_moves(*remove_block(board, state, block_i)) == moves]


def make_minimal(board: Board, cluster: Cluster, max_states: int | None) -> tuple[Board, Cluster] | None:
    """Removes irrelevant blocks one at a time, each time taking the new cluster's fully unsolved position, until every
    block matters. Returns the minimal board and its cluster (puzzle_state is the puzzle), or None when a cluster
    grows beyond max_states."""
    is_minimal = False
    while cluster is not None and not is_minimal:
        irrelevant_block_is = find_irrelevant_blocks(board, cluster.puzzle_state, cluster.moves)
        if irrelevant_block_is:
            board, state = remove_block(board, cluster.puzzle_state, irrelevant_block_is[0])
            cluster = explore(board, state, max_states)
        else:
            is_minimal = True
    if cluster is None:
        return None
    else:
        return board, cluster


def to_grid_rows(board: Board, state: int) -> list[str]:
    """The puzzle text rows: '$' for the special block, letters in reading order of the blocks' top-left cells."""
    size = board.size
    chars = [EMPTY_CHAR] * (size * size)
    offsets = decode_state(board, state)
    cells_per_block = [get_cells(size, block, offset) for block, offset in zip(board.blocks, offsets)]
    for cell in cells_per_block[0]:
        chars[cell] = SPECIAL_CHAR
    for block_char, cells in zip(BLOCK_CHARS, sorted(cells_per_block[1:], key=lambda cells: cells[0])):
        for cell in cells:
            chars[cell] = block_char
    return ["".join(chars[row * size:(row + 1) * size]) for row in range(size)]


def from_grid_rows(grid_rows: list[str]) -> tuple[Board, int]:
    """Parses puzzle text rows (as src/puzzle.lua does: one block per character)."""
    size = len(grid_rows)
    cells_by_char: dict[str, list[tuple[int, int]]] = {}
    for row, grid_row in enumerate(grid_rows):
        for col, char in enumerate(grid_row):
            if char != EMPTY_CHAR:
                cells_by_char.setdefault(char, []).append((row, col))
    placed_blocks = []
    for char, cells in cells_by_char.items():
        row, col = cells[0]
        is_horizontal = len(cells) == 1 or cells[1][0] == row
        lane, offset = (row, col) if is_horizontal else (col, row)
        placed_blocks.append((Block(is_horizontal, lane, len(cells), char == SPECIAL_CHAR), offset))
    return make_board(size, placed_blocks)
