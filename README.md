# pico-block-puzzle

A sliding-block puzzle for PICO-8: slide blocks out of the way so the red block can leave the board through the exit.

## Controls
The game starts with the puzzle list: a grid of tiles ordered by the minimum number of moves. A tile shows your
best and the minimum (`best/min`); green: solved in the minimum, yellow: solved in more moves, gray: unsolved.

| Button | In the list | In a puzzle |
|---|---|---|
| up/down | select the puzzle above/below | move a vertical block one cell |
| left/right | select the previous/next puzzle | move a horizontal block one cell |
| X | start the selected puzzle | select the next horizontal block that can move |
| O | start the selected puzzle | select the next vertical block that can move |

On a keyboard (PICO-8 default keys):

| Button | Key |
|---|---|
| up/down/left/right | cursor keys |
| X | X, V or M |
| O | Z, C or N |
| pause | Enter or P |

The puzzle is solved when the red block has fully left the board through the exit. Then X or O returns to the
list. While playing, the pause menu (pause button) has "restart puzzle" (start afresh, moves 0, the best stays) and
"puzzle list" (leave the puzzle without solving it).

A move is any number of single-cell steps of one block in one direction. Another block, the opposite direction or
pressing X or O starts a new move. The bottom line shows the moves so far (`mvs`), the puzzle's best (`bst`, `--` if
unsolved) and the minimum (`min`, in yellow).

## Development
| Command | What it does |
|---|---|
| `make build` | writes `build/block_puzzle.p8`, one code tab per `src/*.lua` file |
| `make run` | builds and opens the cart in PICO-8 |
| `make test` | runs the logic tests headless |
| `make test-tools` | tests the puzzle generation tools |
| `make mins` | checks each puzzle's stored minimum with `tools/solve.py` |
| `make lint` / `make count` | shrinko8 checks / tokens and size |
| `make check` | test + test-tools + mins + lint + count |

The Python tools (puzzle solver and generator, cart build) are described in `tools/README.md`.

## Puzzle format
`src/puzzles.lua` holds one string per puzzle. Its first line is the minimum number of moves (run
`python3 tools/solve.py src/puzzles.lua` to compute it), then follows a square grid of 5x5 to 7x7 cells, one text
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
An invalid puzzle stops the cart with `puzzle <number>: <code>`.

| Code | Problem |
|---|---|
| `E_MIN_MOVES` | the first line is not a minimum of 1 or more |
| `E_SQUARE` | grid is not square |
| `E_SIZE` | board size is not 5..7 |
| `E_CHARS` | a character other than `.`, `$`, `a`..`z` |
| `E_BLOCK_LEN` | a block is not 2..size-1 cells long |
| `E_NO_SPECIAL` | no special block `$` |

## Save data
`cartdata("raffael_block_puzzle")`: 1 byte per puzzle at 0x5e00 + position - 1 (max 255 puzzles). The last byte
(0x5eff) holds the puzzle set (`puzzle_set` in `src/save.lua`). When the cart starts with another puzzle set than
the saved one, it deletes all records: raise `puzzle_set` whenever puzzles are replaced.

| Value | Meaning |
|---|---|
| 0 | unsolved |
| 1..254 | best move count |
| 255 | 255 or more moves |

A win is saved only if the puzzle was unsolved or the new count is smaller.
