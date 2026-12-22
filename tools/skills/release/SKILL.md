---
name: release
description: Release the current feature branch - commit, tag, push, PR, merge, back to an updated main.
disable-model-invocation: true
argument-hint: major|minor|patch
arguments: [increment]
---

# Release

Version increment: `$increment`

Run the steps in order. On any failure: stop, show the error, change nothing further. Never force-push, never
delete branches, never use --no-verify. Commits and PRs are made as the user only: no Co-Authored-By, no
"Generated with" lines, no mention of Claude.

1. Check the input: `$increment` must be `major`, `minor` or `patch`; otherwise stop and show
   `usage: /release major|minor|patch`.
2. Preconditions: the current branch is not `main`; `gh auth status` succeeds; there are uncommitted changes or
   commits not on `origin/main`.
3. Run `make check-all`. Stop if it fails.
4. Run `make dist` (release files in `build/dist/`). Stop if it fails.
5. Version: latest tag from `git tag --list 'v*' --sort=-v:refname | head -n1`. major: X+1.0.0, minor: X.Y+1.0,
   patch: X.Y.Z+1.
6. Commit message: short and expressive, lowercase, from the changes (`git status`, `git diff HEAD`). Follow
   CLAUDE.md's rules (e.g. no names of commercial games).
7. Pause: show branch, changed files, old -> new version, the commit message and the files in `build/dist/`.
   Continue only after the user's OK; apply their corrections.
8. `git add -A`, `git commit -m "<message>"`, `git tag -a vX.Y.Z -m "vX.Y.Z"`.
9. `git push -u origin <branch>`, then `git push origin vX.Y.Z`.
10. `gh pr create --base main --head <branch> --title "<message>" --body "<vX.Y.Z: 1-3 lines on what changed>"`.
11. `gh pr merge <number> --merge` (merge commit; the branch is kept).
12. `gh release create vX.Y.Z build/dist/* --verify-tag --title "vX.Y.Z" --notes "<the PR body>"`.
13. `git switch main`, `git pull origin main`.
14. Report: commit, tag, PR number and URL, merge commit on main, release URL.
