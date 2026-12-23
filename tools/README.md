# Tools

Python 3 scripts, no extra packages. Run them from the project root. Options: `--help` (or the usage line at the top
of each file).

| File | What it does |
|---|---|
| `build_cart.py` | writes the playable cart `build/block_puzzle.p8`, one code tab per included file (`make build`) |
| `solve.py` | finds each puzzle's minimum and a solution; `--check` verifies minimums, names (`make check-puzzles`) |
| `star_names.txt` | the names for puzzles: IAU star names of 4..8 letters a-z (source in its header) |
| `cluster_analysis.py` | fast model for the generator: explores clusters, applies the rules below |
| `generate_puzzles.py` | searches for puzzles and adds every puzzle it finds to the puzzle pool |
| `puzzle_pool.py` | shows the pool (`stats`) and selects puzzles from it (`select`) |
| `test_puzzle_generation.py` | tests of the generator tools (`make test-tools`); `solve.py` checks the fast model |

## Puzzle format
`src/puzzles.lua` holds one string per puzzle. Its first line is `<min> <name>`: the minimum number of moves (run
`python3 tools/solve.py src/puzzles.lua` to compute it) and the puzzle's name (unique, 1..8 letters a-z; the tools
pick unused names from `tools/star_names.txt`). Then follows a square grid of 5x5 to 7x7 cells, one text
row per board row. Empty lines are ignored. A puzzle's position in the list identifies it in the save data, so
only append new puzzles: never reorder or delete them.

| Character | Meaning |
|---|---|
| `.` | empty cell |
| `$` | special block, exactly one |
| `a`..`z` | other blocks: one letter per block, a straight line of 2..size-1 cells |

A block's orientation decides its axis: horizontal blocks move left/right, vertical blocks up/down. The exit is on the
right side in the special block's row (horizontal) or on the bottom side in its column (vertical).

## Validation errors
An invalid puzzle stops the cart with `puzzle <number>: <code>` (number = position in `src/puzzles.lua`).

| Code | Problem |
|---|---|
| `E_MIN_MOVES` | the first line does not start with a minimum of 1 or more |
| `E_NAME` | the first line has no name of 1..8 letters a-z after the minimum |
| `E_NAME_DUP` | an earlier puzzle has the same name |
| `E_SQUARE` | grid is not square |
| `E_SIZE` | board size is not 5..7 |
| `E_CHARS` | a character other than `.`, `$`, `a`..`z` |
| `E_BLOCK_LEN` | a block is not 2..size-1 cells long |
| `E_NO_SPECIAL` | no special block `$` |

## Puzzle generation
`generate_puzzles.py` collects every puzzle it finds in the puzzle pool (`puzzle_pool/<size>.txt`, not versioned).
`puzzle_pool.py` shows the pool and selects puzzles from it.

| Command | What it does |
|---|---|
| `python3 tools/generate_puzzles.py --size 6 --minutes 10` | fills the 6x6 pool for 10 minutes, aiming high |
| `python3 tools/generate_puzzles.py --size 6 --moves 34 --n 2` | until the pool has 2 with 34 moves; prints them |
| `python3 tools/puzzle_pool.py stats` | puzzle counts by moves and board size |
| `python3 tools/puzzle_pool.py select --counts 5-19:2,20-29:3` | picks puzzles per move count, lists missing ones |

`select` picks the puzzles that differ most from each other, skips symmetric twins of picked puzzles (mirror image or
transpose: they play the same) and balances horizontal and vertical special blocks. More options:

| Option | Meaning |
|---|---|
| `--min-blocks N` | only puzzles with at least N blocks, incl. the special block |
| `--interesting` | only interesting puzzles (see below); also balances how the picks play |
| `--min-distance N` | no puzzle that differs from a picked one in fewer than N cells |
| `--replace` | the picks replace `src/puzzles.lua` (then raise `pzl_set` in `src/save.lua`): its names may be reused |

Printed puzzles are in the `src/puzzles.lua` format, each with a random star name that `src/puzzles.lua` doesn't use
yet (`--seed` makes the pick repeatable). Two runs before pasting can print the same name: `make check-puzzles`
reports it. `python3 tools/solve.py --check <file>` verifies them independently.

### Rules
A cluster is the set of all positions that can be reached from each other. The rules follow M. Fogleman's research:

| Rule | Meaning |
|---|---|
| fully unsolved | the puzzle is the position of its cluster that is farthest from a solution |
| one per cluster | two positions that can reach each other are the same puzzle |
| no full line | no row full of horizontal blocks, no column full of vertical blocks (it never moves) |
| special lane | no other block of the special block's orientation in its row/column |
| minimal | every block matters: removing any block lowers the minimum moves |

Unlike Fogleman's database, the pool also keeps non-minimal puzzles: each line records its number of irrelevant
blocks (blocks whose removal doesn't lower the moves). These may work as decoys. `select` and `--moves` take
minimal puzzles only, unless `--max-irrelevant` allows more.

### Interesting puzzles
Many puzzles only ask to push the blocks in the way aside, one after the other: more moves, but nothing to think about.
`select --interesting` skips them. It looks at **all** shortest solutions of a puzzle:

| Measure | Meaning |
|---|---|
| counterintuitive moves | fewest moves that put a block onto the exit path (the cells between the special block and the exit) or move the special block away from the exit; players tend to avoid such moves |
| blocks moved once | most blocks, without the special block, that move exactly once: they are only pushed aside |

A puzzle is interesting when it needs at least 1 counterintuitive move and its blocks moved once are at most 1/2 of the
moves (up to 9 moves) or 1/3 (from 10 moves). A longer solution may still avoid the counterintuitive moves.

`--interesting` also balances the picks by how they play: the special block's distance from the board's edge, the number
of blocks on the exit path at the start, and the kinds of counterintuitive moves.

The first run measures the pool's puzzles on all CPU cores (minutes) and keeps the results in
`puzzle_pool/<size>_interest.txt`; later runs only measure new puzzles.

### Search
Simulated annealing, after Fogleman's generator: random changes to a board (add, remove or relocate a block), kept
when the puzzle gets closer to the target moves, and sometimes when not, less often as time goes on. Each change
starts from the cluster's fully unsolved position. Each CPU core runs its own search (`--jobs`); `--seed` with
`--jobs 1 --max-evaluations N` gives repeatable runs.

### Pool format
One puzzle per line: `moves cluster_size n_blocks n_irrelevant_blocks grid`, grid rows joined by `/`. The pool is
append-only, so later runs and `select` reuse every earlier result.
