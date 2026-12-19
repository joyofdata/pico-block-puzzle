# pico-block-puzzle

A sliding-block puzzle for PICO-8: slide blocks out of the way so the red block can leave the board through the exit.

## Controls
| Button | Action |
|---|---|
| X | select the next horizontal block |
| O | select the next vertical block |
| arrows | move the selected block one cell |

## Development
| Command | What it does |
|---|---|
| `make build` | writes `build/block_puzzle.p8`, one code tab per `src/*.lua` file |
| `make run` | builds and opens the cart in PICO-8 |
| `make test` | runs the logic tests headless |
| `make lint` / `make count` | shrinko8 checks / tokens and size |
| `make check` | test + lint + count |

## Puzzle format
`src/puzzles.lua` holds one string per puzzle: a square grid of 5x5 to 7x7 cells, one text row per board row.
Empty lines are ignored.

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
| `E_SQUARE` | grid is not square |
| `E_SIZE` | board size is not 5..7 |
| `E_CHARS` | a character other than `.`, `$`, `a`..`z` |
| `E_BLOCK_LEN` | a block is not 2..size-1 cells long |
| `E_NO_SPECIAL` | no special block `$` |
