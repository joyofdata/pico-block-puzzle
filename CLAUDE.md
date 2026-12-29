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
- Controls: arrow buttons move the selected block one cell per press; holding an arrow
  repeats with PICO-8's default `btnp` timing (first repeat after 15 frames = 0.5 s, then every 4 frames).
  X cycles the selection through horizontal blocks, O through vertical blocks, in reading order (by the block's
  top-left cell: row, then column; wrapping around). Blocks that can't move are skipped; if none of that orientation
  can move, the selection stays. Nothing is selected when a puzzle starts.
- A move ("slide") = any number of continuous single-cell steps of one block in one direction: 3 cells right = 1
  slide; 1 right and 1 back = 2 slides. Moves are counted in slides. Pressing X or O also ends the current move.
- The bottom centre shows `mvs:<n>  bst:<best>  min:<min>`, padded to 3/2/2 chars (best `--` if unsolved, `99` for 99
  or more; min = fewest possible moves); `min:<min>` in yellow.
- Solved: the player slides the special block through the exit, one cell per press, until it has fully left the
  board. Only the special block can leave the board, and only through the exit.
- Three goal levels: solved (special block moved off the board); solved in fewer moves than the player's own best on
  that puzzle (needs a saved best per puzzle; later, if it can be done satisfyingly on PICO-8); solved with the
  minimum number of moves.
- Puzzles (board size + initial block positions) are grouped by difficulty, based on the number of moves needed
  (e.g. easy 1-5, advanced 6-10; the numbers are examples only).
- Puzzle list: shown when the game starts, after a win (X or O) and via the pause menu item "puzzle list" (only
  while playing). A grid of tiles, 5 per row, ordered by min, then name (reading order). A tile shows `best/min`, 2
  chars each (best `-` if unsolved, `99` for 99 or more; min = fewest possible moves). Tile colour: green (best =
  min), yellow (best > min), light gray (unsolved). A tagged puzzle's tile has a 3 px line in the tag's colour along
  its left edge. The selected tile has a white frame; the top line shows it as
  `<name>  <size>x<size>`. When the game starts, the first unsolved puzzle is selected (all solved: the first puzzle);
  returning to the list keeps the selection. Arrows move one tile (left/right wrap across
  rows; nothing happens where there is no tile); a held arrow skips every other tile in its direction (up/down: every
  other row) from its first repeat on and stops at the end of the list, no cycling. The rows scroll with the
  selection. X: start the puzzle. O does nothing.
- No undo. Pause menu items while playing (also after the win): "restart puzzle", "puzzle list", two tag items, "info";
  on the list: "info". A restart starts the puzzle afresh (moves 0, nothing selected); the saved best stays.
- Players can tag a puzzle blue or pink. PICO-8 allows 5 own pause menu items, so only the tag items that apply are
  shown: "tag blue" and "tag pink" without a tag, else the other colour and "untag". The tag shows only in the puzzle
  list: menu items can't be coloured, and a cart isn't told which one is highlighted.
- "info" shows a box over the current screen (white, black frame, black text): `block puzzle` at twice the size,
  its letters in the block colours in order without yellow (repeating); `by raffael`; the version without "v"
  (`ver` in `src/main.lua`); an empty line; the repo URL in 2 lines (`github.com/joyofdata/`,
  `pico-block-puzzle`). It also shows when the game starts, over the puzzle list. Other input is ignored while it
  shows; X or O closes it.
- While playing, the top centre shows `puzzle <name>`. After the win a trophy (32x32 sprite, transparent
  background) shows at the centre of the board, scaled up; it pulsates between 56 and 64 px every 1.6 s and,
  out of sync with that, glows every second (cup brighter for 0.2 s). The puzzle takes no more input; X or O
  returns to the list.
- Sound effects on the puzzle list: a short high beep when an arrow changes the selection (also on repeats while
  held; silent where there is no tile).
- Sound effects while playing: a step sound for each cell a block moves (the last step plays the win sound
  instead); a blocked sound when an arrow along the selected block's axis can't move it, only on a fresh press (not
  while held; silent across the axis or with nothing selected); a select sound when X or O changes the selection.
  Sounds: step = quiet wooden click; blocked = dull low thud; select = soft high blip; win = music pattern 0
  (`win_mus`), a ~1.9 s fanfare over the bVI-bVII-I cadence: square lead, triangle bass, drums (channels 0..2;
  channel 3 stays free for SFX). Music SFX start at slot 8 (0..7: game sounds, custom instruments).

### Puzzle data (decided)
- Puzzles live in a dedicated, human-readable, editable and diffable Lua file that is compiled into the cart.
- Format: text grids, one Lua string per puzzle (see `tools/README.md`). The first line of each puzzle is
  `<min> <name>`: its minimum, computed with `tools/solve.py` (`make check-all` verifies every stored minimum), and its
  name.
- Players know a puzzle by its name, not by a number (a number suggests an order that means nothing). Names are
  unique, 1..8 letters a-z, given by the tools (see `tools/CLAUDE.md`).
- The cart ships 200 puzzles, all 6x6, enough for most players. Ambitious players should later be able to manage
  puzzles somehow (open). Findings (manual): puzzles in code can't be changed at runtime; a data cart (bytes in a
  second cart's sprite/map/sound area, read with `reload`, written with `cstore`) could hold player puzzles and
  records. Not now: puzzles stay in `src/puzzles.lua`, records in cartdata.
- The 200 puzzles spread over 8..40 minimum moves, roughly uniform with an emphasis on 10..30: 5 per value for 8-9, 8
  for 10-14, 7 for 15-30, 5 for 31-36, 2 for 37-40; the move count, not tiers, is what players choose by.
- No similar or boring puzzles, as far as possible: picked for the largest difference (at least 12 cells) and a balance
  of how they play, no symmetric twins, no irrelevant blocks, at least 6 blocks, only interesting puzzles (rule in
  `tools/README.md`: solving needs counterintuitive moves, few blocks are only pushed aside once).
- Puzzles come from the generator in `tools/` (specs in `tools/CLAUDE.md`).
- A puzzle's position in `src/puzzles.lua` identifies it in the save data (never shown): the list is append-only.

### Save data (decided)
- `cartdata` id `raffael_block_puzzle`; 1 byte per puzzle at 0x5e00 (max 204 puzzles): 0 = unsolved,
  1..254 = best move count, 255 = 255 or more. A win is saved only if the puzzle was unsolved or the count is
  smaller.
- Tags: 2 bits per puzzle at 0x5ecc..0x5efe: 0 = none, 1 = blue, 2 = pink.
- The cart's puzzles are the only puzzles there ever were: when puzzles are replaced, no data of the old ones
  remains. The last byte (0x5eff) holds the puzzle set; a cart with another set deletes all records and tags in
  place (one save file, nothing left behind).

### Look (decided)
- Blocks are drawn as rectangles; sprites come later. Special block red; every other block a colour by its
  letter (`a` = 1st, ...) from the 11 colours that aren't black, white, gray or red, bright first, repeating after
  the 11th. Selected block outlined. The board's frame is white, the background dark blue. Tag colours: blue (12) and
  pink (14). Colours are named constants in `src/draw.lua`.
- The board has the same size for 5x5, 6x6 and 7x7 (104 px inside the frame), so the space above and below it is
  identical. Cells are whole pixels (20/17/14 px), centred in the board. Blocks are 2 px apart; the gap between
  blocks and frame is 3/2/4 px (5x5/6x6/7x7). `puzzle <name>` (top) and the move counter (bottom) are 3 px from the
  frame and from the screen edge.
- Parts of the special block outside the board's cells are not drawn.
- After each step, the moved block is drawn half a cell back for 1 frame, then a quarter cell back for 1 frame.

### Ideas (not decided)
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
  sprites, SFX and music are edited there.
- Indentation: 2 spaces in `src/`; `make build` turns it into 1 space (PICO-8 convention) in the build cart and all
  release files.
- Releases: `/release` (skill in `tools/skills/release/`, versioned), which has the steps. The label image is captured
  once by the user and versioned in `block_puzzle.p8`. As many release steps as possible are programmed
  (`tools/skills/release/release.py`, make) instead of written as text.
- Game code (`src/*.lua`) stays readable in the PICO-8 editor (~32 chars visible): lines of at most 64 chars
  (`make check-lines`), short names (abbreviations listed in `README.md`, section "Code"), few and terse comments;
  details go in `README.md`. Tests and Python only follow the game code's names (120 chars, longer names allowed).
- Sprites are versioned in the `__gfx__` section of `block_puzzle.p8` and edited in PICO-8 on that source cart
  only, never on `build/block_puzzle.p8` (`make build` overwrites it). The same holds for SFX and music
  (`__sfx__`, `__music__`; slots named in `src/main.lua`); Claude may also write them as text when asked.

### License (decided)
- GPL v3 or later (`LICENSE`), copyright Raffael Vogler. `README.md` (section "License") adds a permission to share the
  game combined with the PICO-8 player (HTML and binary exports).
- Every code file (Lua, Python, `.p8`, `Makefile`) starts with the line
  `(c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later` as a comment (64 characters in Lua). It comes after a
  `#!` line, and in `block_puzzle.p8` after title and author (PICO-8 uses the first two comments as label text).

### Open questions
- How ambitious players manage puzzles.
