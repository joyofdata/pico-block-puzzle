# Block Puzzle for PICO-8

A sliding-block puzzle for PICO-8: slide blocks out of the way so the red block can leave the board through the exit.

(https://raffael-de.itch.io/pico-block-puzzle)

| Puzzle list | A puzzle of medium difficulty |
|:---:|:---:|
| <img src="docs/list.png" alt="Puzzle list: tiles with best and minimum moves in green, yellow and gray" width="256" /> | <img src="docs/puzzle.png" alt="Puzzle dofida: a 6x6 board with coloured blocks, minimum 20 moves" width="256" /> |

## Download
The links point to the latest release; older versions are on the
[releases page](https://github.com/joyofdata/pico-block-puzzle/releases).

| To play | Download |
|---|---|
| in PICO-8 | [block_puzzle_v1-4-0.p8.png](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0.p8.png) or the text cart [block_puzzle_v1-4-0.p8](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0.p8) |
| in a browser | [block_puzzle_v1-4-0_html.zip](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0_html.zip): unpack, open `index.html` |
| on Windows | [block_puzzle_v1-4-0_windows.zip](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0_windows.zip) |
| on Linux | [block_puzzle_v1-4-0_linux.zip](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0_linux.zip) |
| on a Mac | [block_puzzle_v1-4-0_osx.zip](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0_osx.zip) |
| on a Raspberry Pi | [block_puzzle_v1-4-0_raspi.zip](https://github.com/joyofdata/pico-block-puzzle/releases/download/v1.4.0/block_puzzle_v1-4-0_raspi.zip) |

## Controls
The game starts with the info box (game, author, version, repository; X or O closes it) over the puzzle list: a
grid of tiles ordered by the minimum number of moves, then by name. Each puzzle is named after a star; the top line
shows the selected puzzle's name and board size. A tile shows your best and the minimum (`best/min`); green: solved
in the minimum, yellow: solved in more moves, gray: unsolved. A blue or pink line along a tile's left edge is the
puzzle's tag (see below). When the game starts, the first unsolved puzzle is
selected.

| Button | In the list | In a puzzle |
|---|---|---|
| up/down | select the puzzle above/below; held: every other row | move a vertical block one cell |
| left/right | select the previous/next puzzle; held: every other one | move a horizontal block one cell |
| X | start the selected puzzle | select the next horizontal block that can move |
| O | - | select the next vertical block that can move |

On a keyboard (PICO-8 default keys):

| Button | Key |
|---|---|
| up/down/left/right | cursor keys |
| X | X, V or M |
| O | Z, C or N |
| pause | Enter or P |

The puzzle is solved when the red block has fully left the board through the exit. Then X or O returns to the
list. While playing, the pause menu (pause button) has "restart puzzle" (start afresh, moves 0, the best stays),
"puzzle list" (leave the puzzle without solving it), "tag blue", "tag pink" and "untag" (mark the puzzle in the list;
only the two that apply are shown) and "info" (game name, author, version and repository; X or O closes it). In the
list, the pause menu has "info".

A move is any number of single-cell steps of one block in one direction. Another block, the opposite direction or
pressing X or O starts a new move. The bottom line shows the moves so far (`mvs`), the puzzle's best (`bst`, `--` if
unsolved) and the minimum (`min`, in yellow).

## Development
| Command | What it does |
|---|---|
| `make build` | writes `build/block_puzzle.p8`, one code tab per `src/*.lua` file |
| `make run` | builds and opens the cart in PICO-8 |
| `make dist` | release files in `build/dist/`, named with the version (`block_puzzle_v1-2-0.p8`): cart, `.p8.png`, HTML zip, binary zips (needs the label image) |
| `make test` | runs the logic tests headless |
| `make test-tools` | tests the puzzle generation tools |
| `make check-puzzles` | checks each puzzle's stored minimum and name with `tools/solve.py` |
| `make check-lines` | lists game code lines over 64 characters (see "Code") |
| `make lint` / `make count` | shrinko8 checks / tokens and size |
| `make check-all` | test + test-tools + check-puzzles + check-lines + lint + count |

The Python tools (puzzle solver and generator, cart build), the puzzle format and the validation errors are
described in `tools/README.md`.

`make build` turns the 2-space indentation of `src/` into 1 space (PICO-8 convention) in the build cart and all
release files. The label image (`.p8.png`, binary icon, HTML) is stored in `block_puzzle.p8`: to replace it, open
that source cart in PICO-8 (absolute path, see sprites below), run it with Ctrl-R, press Ctrl-7 on the wanted screen,
then Esc and save with Ctrl-S. Not with `make run`: it opens the build cart, which `make build` overwrites.

Sprites are stored in `block_puzzle.p8` (section `__gfx__`, one hex digit per pixel). Edit them in PICO-8 on that
source cart, never on `build/block_puzzle.p8`, which `make build` overwrites: open it with
`~/programs/pico-8/pico8 -windowed 1 $PWD/block_puzzle.p8` (absolute path: PICO-8 resolves relative paths
against its own carts folder), press Esc for the editors, draw, save with Ctrl-S, then review
the `__gfx__` diff in VS Code. The trophy shown after a win is the 4x4 sprites from sprite 1 (`sprs.trophy`).

Releases are made with the Claude Code skill `tools/skills/release/SKILL.md` (`/release major|minor|patch`): checks,
version in the game, commit, tag, PR, merge and a GitHub Release with the `make dist` files. Its steps are programmed
in `tools/skills/release/release.py` (`check`, `version`, `publish`). Claude Code finds it through a symlink in
the gitignored `.claude/`; after cloning: `mkdir -p .claude/skills && ln -s ../../tools/skills/release
.claude/skills/release`.

## Save data
`cartdata("raffael_block_puzzle")`: 1 byte per puzzle at 0x5e00 + position - 1 (max 204 puzzles). The last byte
(0x5eff) holds the puzzle set (`pzl_set` in `src/save.lua`). When the cart starts with another puzzle set than
the saved one, it deletes all records and tags: raise `pzl_set` whenever puzzles are replaced.

| Value | Meaning |
|---|---|
| 0 | unsolved |
| 1..254 | best move count |
| 255 | 255 or more moves |

A win is saved only if the puzzle was unsolved or the new count is smaller.

Tags take 2 bits per puzzle at 0x5ecc..0x5efe, 4 puzzles per byte, the first one in the lowest bits: 0 = none, 1 = blue,
2 = pink (the index in `clrs.tags`).

## Code
The game code (`src/*.lua`) is meant to be read and edited in the PICO-8 code editor too, which shows only about 32
characters per line. So it is kept compact: lines of at most 64 characters (2-space indent), short names and few,
short comments. Tests (`test/`) and the Python tools follow the game code's names but not its style.

### Abbreviations
One abbreviation per concept, also as part of longer names (`pzl_i`, `mv_blk`, `cls_fst`).

| Short | Meaning |
|---|---|
| `bgr` | background |
| `blk`, `blx` | block, blocks |
| `blkd` | blocked |
| `brd` | board |
| `cl`, `cls` | cell, cells (`cls` only inside names: `cls()` is a built-in) |
| `clr`, `clrs` | colour, colours |
| `cs` | a block's cells (local) |
| `d` | direction: -1 or 1 (list: steps in tiles) |
| `err` | error code |
| `fst`, `lst` | first, last |
| `frm` | frame |
| `gm` | game |
| `h`, `v` | horizontal, vertical |
| `hdr` | header (line) |
| `i`, `idx` | index (`pzl_i`: position in `pzls`) |
| `lyt` | layout |
| `mk_` | make (creates a table) |
| `msg` | message |
| `mus` | music (pattern; `music()` is a built-in) |
| `mv`, `mvs` | move, moves |
| `n_` | number of (`n_mvs`) |
| `ofs` | offset |
| `orient` | orientation: `"H"` or `"V"` |
| `pzl`, `pzls` | puzzle, puzzles |
| `sel` | selected, selection |
| `snd`, `snds` | sound, sounds (`sfx()` is a built-in; `snds`: SFX slot numbers) |
| `spec` | special (block) |
| `sprs` | sprite numbers (`spr()` is a built-in) |
| `st` | state |
| `sz` | size |
| `txt` | text |
| `ver` | version (`"X.Y.Z"`, set by `/release`) |
| `w`, `ht` | width, height |
| `x0` | left edge |

### Tables
| Table | Fields |
|---|---|
| `pzl` | `min_mvs` (fewest possible moves), `name`, `sz` (rows = columns), `grid_rows` (text rows), `blx` |
| `blk` | `blk` (its letter, `$` = special), `col`, `row` (top-left cell, 1-based), `len`, `orient`, `ofs` (drawn this many quarter cells back along its axis; after a step 2, then 1, then 0, one value per frame, by `src/main.lua`) |
| `brd` | `sz`, `blx` (copies, sorted by top-left cell in reading order), `sel_blk`, `n_mvs`, `lst_blk` and `lst_d` (the current move's block and direction) |
| `list` | `pzl_is` (puzzle indexes in tile order: by `min_mvs`, then name), `sel_i` (selected tile), `fst_row` (top row on screen) |
| `gm` | `st` (`"list"` or `"play"`), `pzls`, `list`, `pzl_i`, `brd`, `is_solved`, `held` (`btn()` bitfield of the last frame: tells a held button from a fresh press) |

An invalid puzzle stops the cart with an error code (see `tools/README.md`).

### Layout (`src/draw.lua`)
- `lyt`: the board is 104 px inside the frame for every size, centred (frame at x = y = 11 and 116). Cells are
  20/17/14 px (5x5/6x6/7x7), centred in the board; `init_lyt` keeps at least 1 px padding, so the gap between a
  block and the frame is at least the 2 px between blocks.
- `list_lyt`: a grid of tiles in reading order. A tile is its text (5 chars) with 2 px padding; the selected tile's
  frame lies 1 px outside it, in the gap. The first row's frame starts `txt_gap` below the top line, the last row's
  frame ends `txt_gap` above the screen's bottom. A tag covers the tile's left 3 px, behind
  the text.

## License
Copyright (C) 2026 Raffael Vogler

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public
License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later
version. It comes without any warranty. See [LICENSE](LICENSE) for the full text.

Additional permission under GNU GPL version 3 section 7: you may combine this program with the PICO-8 player that
PICO-8 adds when it exports a cartridge (HTML, binaries), and convey the result. The player itself is not covered by
the GPL; PICO-8's own license applies to it.
