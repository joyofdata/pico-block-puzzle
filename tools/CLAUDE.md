# tools: puzzle generation

Puzzle generation is a subject of its own, separate from the cart. Its output is puzzle texts for `src/puzzles.lua`.
The cart-wide rules in the root `CLAUDE.md` apply here too (e.g. no names of commercial games). Usage, rules and the
pool format are in `tools/README.md`.

## Specs (decided)
- Our own generator (option B, 2026-12-21). Puzzles from existing databases are not reused: they have no license,
  and one of them contains a commercial game's puzzles.
- Python 3 without extra packages, one search per CPU core (`--jobs`). A C core is only an option if Python turns
  out too slow, and it would be a separate decision with the user.
- `solve.py` stays the slow, independent checker of `cluster_analysis.py`: keep the two implementations separate.
- The ideas come from M. Fogleman's research: fully unsolved position, one puzzle per cluster, no full line, special
  lane, minimal, simulated annealing. Exception: non-minimal puzzles stay in the pool with their number of
  irrelevant blocks (possible decoys). Fogleman's only stated reason for the minimal rule is database size, not
  puzzle quality. Selection takes minimal puzzles unless told otherwise.
- The pool (`puzzle_pool/`) is a gitignored cache. Runs are repeatable via `--seed` (with `--jobs 1
  --max-evaluations N`). Only the selected puzzles in `src/puzzles.lua` are reviewed in diffs.
- Interesting puzzles (2026-12-23): at least 1 counterintuitive move, blocks moved once at most 1/2 (up to 9 moves) or
  1/3 (from 10) of the moves, over all shortest solutions (`tools/README.md`, "Interesting puzzles"). The minimum moves
  stay the measure of difficulty: studies of human players found it predicts difficulty well for this puzzle type.
- Puzzle names: the tools give each printed puzzle a random unused IAU star name of 4..8 letters
  (`tools/star_names.txt`). A later puzzle set may reuse names or use another name source.

## Tuning findings (2026-12-21, 6x6, 12 cores, 2 min per run, single runs: noisy)
- Continuing each change from the cluster's fully unsolved position beats continuing from the mutated layout:
  highest moves 37 vs 34.
- Start temperature 5 (default) found the most puzzles. 2 reached 42 moves but found fewer puzzles; 20 (Fogleman's)
  reached 33.
- Run length 1000 beats 10000 (28 vs 22 moves, with the old layout-based variant).

## Measurement (2026-12-21, 5 min per size, 12 cores)
| Size | Clusters/s | Pool entries (minimal) | Highest moves | Minimal with 30+ moves |
|---|---|---|---|---|
| 5x5 | 3151 | 53275 (16163) | 20 | 0 |
| 6x6 | 83 | 10477 (5692) | 43 | 53 |
| 7x7 | 12 | 1617 (883) | 40 | 7 |

- 7x7 is slow because its clusters are large: 111 searches exceeded `--max-states` (200000).
- `solve.py` confirmed all 218 pool puzzles with 25+ moves.

## Open
- The maximum moves of 5x5 are unknown: 20 was found in 5 minutes.
- Consecutive finds of one search can look alike (e.g. the same row of blocks). Random selection from a large pool
  hides this, but it may show in the thin 35+ range.
- `make check-puzzles` runs `solve.py` on every puzzle and `make test-tools` checks every cart puzzle several times
  (up to about 2 s per solve of a hard puzzle). Both use all CPU cores.
