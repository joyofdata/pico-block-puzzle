---
name: release
description: Release the current feature branch - commit, tag, push, PR, merge, back to an updated main.
disable-model-invocation: true
argument-hint: major|minor|patch
arguments: [increment]
---

# Release

Version increment: `$increment`

Run the steps in order. The programmed steps are in `release.py` (next to this file; run from the repository root
as `python3 tools/skills/release/release.py ...`); it stops with an error on any failure. On any failure: stop, show
the error, change nothing further. Never force-push, never delete branches, never use --no-verify. Commits and PRs
are made as the user only: no Co-Authored-By, no "Generated with" lines, no mention of Claude.

1. Check the input: `$increment` must be `major`, `minor` or `patch`; otherwise stop and show
   `usage: /release major|minor|patch`.
2. `release.py check`: `gh` is logged in, there is something to release (uncommitted changes or commits not on
   `origin/main`). Exit code 2: the current branch is `main` or `master`. Releases are normally made from a dedicated
   branch, so ask the user whether that is correct; only on their yes run `release.py check --on-main`, else stop.
3. `release.py version $increment`: the next version from the latest tag `vX.Y.Z`, written into the game
   (`ver = "X.Y.Z"` in `src/main.lua`, no "v"; the info box shows it) and into the README's
   download links (the file names contain the version). Prints `old -> new`.
4. `make check-all dist`: checks, then the release files in `build/dist/`.
5. Commit message: short and expressive, lowercase, from the changes (`git status`, `git diff HEAD`). Notes (PR body
   and release notes): `vX.Y.Z: <1-3 lines on what changed>`. Follow CLAUDE.md's rules (e.g. no names of commercial
   games).
6. Pause: show branch, changed files, old -> new version, the commit message, the notes and the files in
   `build/dist/`. Continue only after the user's OK; apply their corrections.
7. `release.py publish X.Y.Z "<message>" "<notes>"`: `git add -A`, commit, tag `vX.Y.Z`, push branch and tag; on a
   dedicated branch also PR to `main` and merge it (merge commit, the branch is kept); GitHub Release with the
   `build/dist/` files; back to an updated `main`. Prints commit, tag, PR URL, the latest commit on `main` and the
   release URL.
8. Report what `publish` printed.
