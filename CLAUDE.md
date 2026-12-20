# pico-block-puzzle

## Rules
- Never name existing commercial games of this puzzle genre in any file that may become public (code, comments,
  docs, commit messages, puzzle data). Describe the genre instead ("sliding-block puzzle").
- In text, the action buttons are called "O" and "X" (in code: the glyph constants 🅾️ and ❎).

## Specs and ideas
Maintained by Claude from the user's statements. "Decided" = stated by the user; "Open" = not decided yet.
Claude's proposals are only recorded once the user accepts them.

### Game (decided)
- Single-player sliding-block puzzle: move blocks on a board to free a path for a special block, which must leave the
  board through an exit.
- Board size 5x5, 6x6 or 7x7.
- Blocks are nx1 or 1xn with length 2..board size-1. nx1 (horizontal) blocks move only horizontally, 1xn (vertical)
  blocks only vertically: a block's orientation always decides its axis.
- The special block is 2x1 or 1x2 (1x1 would be ambiguous, longer is unnecessary). It is red. Validation doesn't
  enforce length 2 (a longer special block still works); the general block length rule applies.
- One exit per puzzle, not part of the puzzle data: on the right side in the special block's row (horizontal special
  block), on the bottom side in its column (vertical special block).
- Controls: arrow buttons move the selected block one cell per press (hold-to-repeat decided later by feel).
  X cycles the selection through horizontal blocks, O through vertical blocks, in reading order (by the block's
  top-left cell: row, then column; wrapping around). Nothing is selected when a puzzle starts.
- A move ("slide") = any number of continuous single-cell steps of one block in one direction: 3 cells right = 1
  slide; 1 right and 1 back = 2 slides. Moves are counted in slides.
- Solved: the player slides the special block through the exit, one cell per press, until it has fully left the
  board. Only the special block can leave the board, and only through the exit.
- Three goal levels: solved (special block moved off the board); solved in fewer moves than the player's own best on
  that puzzle (needs a saved best per puzzle; later, if it can be done satisfyingly on PICO-8); solved with the
  minimum number of moves.
- Puzzles (board size + initial block positions) are grouped by difficulty, based on the number of moves needed
  (e.g. easy 1-5, advanced 6-10; the numbers are examples only).
- First version: a random puzzle when the game starts or when the previous puzzle is solved.
- No undo. Restart the current puzzle via the pause menu.
- Iteration 2: after the win a "solved!" message shows and input stops (next puzzle / restart come later).

### Puzzle data (decided)
- Puzzles live in a dedicated, human-readable, editable and diffable Lua file that is compiled into the cart.
- Format: text grids, one Lua string per puzzle (see `README.md`).
- The cart ships about 100 puzzles, enough for most players. Ambitious players should later be able to manage
  puzzles somehow (open).
- Start with existing (hand-made) puzzles; puzzle generation is postponed to a later iteration.
- A puzzle's position in `src/puzzles.lua` identifies it in the save data: the list is append-only.

### Save data (decided)
- `cartdata` id `raffael_block_puzzle`; 1 byte per puzzle at 0x5e00 (max 256 puzzles): 0 = unsolved,
  255 = solved with unknown move count. Later the byte holds the best move count (max 254, keep the smaller).

### Look (decided)
- Iteration 1 draws blocks as rectangles; sprites come later. Colours by orientation (horizontal vs vertical), special
  block red, selected block outlined. Colours are named constants in `src/draw.lua`.

### Ideas (not decided)
- Puzzle generation: brute force (random configurations, solve, keep solvable ones under a move limit as candidates
  per difficulty) or a more systematic algorithm (enumerate positions and search backwards from solved ones). Tool
  options: Python (Jupyter notebook), a Lua generator script, or generation inside the cart (user doubts this is
  feasible).
- Puzzle selection: a list of unsolved or not-optimally-solved puzzles to choose from (limits of storage and list
  handling unclear).
- Sprites and music may be treated as optional configuration that doesn't need versioning.

### Development process (decided)
- Iteration-based: the first iteration covers the basics, then features are added or changed step by step. No
  implementing many features at once.
- After each iteration the user reviews the changes and commits/pushes, or asks Claude to.
- Build step: `block_puzzle.p8` is the source cart (`#include` list in tab order).
  `make build` generates `build/block_puzzle.p8` with each included `src/*.lua` file in a code tab of its own, so
  the PICO-8 editor shows all code in tabs. The build cart is an artefact and not versioned (`build/` in
  `.gitignore`, as is `.vscode/`).
- Code is a mix of Claude's code and the user's own edits in VS Code. Code is never edited in the PICO-8 editor;
  sprites, SFX and music will be edited there later.
- Indentation: 2 spaces in VS Code; 1 space (PICO-8 convention) in carts as seen in the PICO-8 editor or by players
  (release build step, later iteration).
- How to keep sprites, SFX and music in sync with git: decided when art work starts.

### Iterations
1. Board, puzzle data format, selection cycling, cell-by-cell moves (6x6, one puzzle; no move counting, no win
   detection, rectangles only). Done.
2. Win detection (special block slides out through the exit, "solved!" message) and saving which puzzles were
   solved. **Current.**
3. Later iterations (order open): move counting, restart via pause menu, several puzzles of all sizes
   with random selection, minimum moves per puzzle, puzzle generation, saved bests, release build with 1-space
   indentation, sprites/SFX/music, puzzle selection lists.

### Open questions
- How ambitious players manage puzzles.
- Hold-to-repeat for arrow moves.
