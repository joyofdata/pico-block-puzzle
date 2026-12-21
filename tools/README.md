# Tools

Python 3 scripts, no extra packages. Run them from the project root. Options: `--help` (or the usage line at the top
of each file).

| File | What it does |
|---|---|
| `build_cart.py` | writes the playable cart `build/block_puzzle.p8`, one code tab per included file (`make build`) |
| `solve.py` | finds each puzzle's minimum moves and a solution; `--check` compares the stored minimums (`make mins`) |
| `cluster_analysis.py` | fast model for the generator: explores clusters, applies the rules below |
| `generate_puzzles.py` | searches for puzzles and adds every puzzle it finds to the puzzle pool |
| `puzzle_pool.py` | shows the pool (`stats`) and selects puzzles from it (`select`) |
| `test_puzzle_generation.py` | tests of the generator tools (`make test-tools`); `solve.py` checks the fast model |

## Puzzle generation
`generate_puzzles.py` collects every puzzle it finds in the puzzle pool (`puzzle_pool/<size>.txt`, not versioned).
`puzzle_pool.py` shows the pool and selects puzzles from it.

| Command | What it does |
|---|---|
| `python3 tools/generate_puzzles.py --size 6 --minutes 10` | fills the 6x6 pool for 10 minutes, aiming high |
| `python3 tools/generate_puzzles.py --size 6 --moves 34 --n 2` | until the pool has 2 with 34 moves; prints them |
| `python3 tools/puzzle_pool.py stats` | puzzle counts by moves and board size |
| `python3 tools/puzzle_pool.py select --counts 5-19:2,20-29:3` | picks puzzles per move count, lists missing ones |

`select` skips symmetric twins of picked puzzles (mirror image or transpose: they play the same) and balances
horizontal and vertical special blocks.

Printed puzzles are in the `src/puzzles.lua` format. `python3 tools/solve.py --check <file>` verifies them
independently.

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

### Search
Simulated annealing, after Fogleman's generator: random changes to a board (add, remove or relocate a block), kept
when the puzzle gets closer to the target moves, and sometimes when not, less often as time goes on. Each change
starts from the cluster's fully unsolved position. Each CPU core runs its own search (`--jobs`); `--seed` with
`--jobs 1 --max-evaluations N` gives repeatable runs.

### Pool format
One puzzle per line: `moves cluster_size n_blocks n_irrelevant_blocks grid`, grid rows joined by `/`. The pool is
append-only, so later runs and `select` reuse every earlier result.
