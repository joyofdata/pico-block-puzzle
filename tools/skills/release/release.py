#!/usr/bin/env python3
# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""Programmed steps of the /release skill (SKILL.md runs them in order). Each step stops with exit code 1 and a
message on failure; nothing after a failed command runs.

usage: release.py check [--on-main]                  preconditions; exit 2 on main/master unless --on-main
       release.py version major|minor|patch          next version from the latest tag, written into the game and
                                                 into the README's download links
       release.py publish <X.Y.Z> <message> <notes>  commit, tag, push, PR + merge (not on main), GitHub Release
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]  # tools/skills/release/release.py -> repository root
VER_PATH = ROOT / "src" / "main.lua"
VER_PATTERN = re.compile(r'^ver = "([^"]*)"', re.MULTILINE)  # the game's version line, e.g. ver = "0.13.0"
README_PATH = ROOT / "README.md"
# a download link of the README up to the end of the base name, e.g.
# [block_puzzle_v1-2-0.p8](https://github.com/.../releases/download/v1.2.0/block_puzzle_v1-2-0
LINK_PATTERN = re.compile(r"\[block_puzzle(?:_v\d+-\d+-\d+)?([\w.]*)\]\((https://[^)\s]*/releases)/"
                          r"(?:latest/download|download/v[\d.]+)/block_puzzle(?:_v\d+-\d+-\d+)?")
DIST_DIR = ROOT / "build" / "dist"
BASE_BRANCH = "main"
MAIN_BRANCHES = ("main", "master")
INCREMENTS = ("major", "minor", "patch")


def run(*args: str) -> str:
    """Runs a command in the repository root; returns its stdout, stripped. Stops the script if it fails."""
    result = subprocess.run(args, cwd=ROOT, capture_output=True, text=True)
    if result.returncode != 0:
        sys.exit(f"failed: {' '.join(args)}\n{result.stdout}{result.stderr}")
    else:
        return result.stdout.strip()


def current_branch() -> str:
    return run("git", "branch", "--show-current")


def latest_version() -> str:
    """Latest tag vX.Y.Z, without the "v"."""
    tags = run("git", "tag", "--list", "v*", "--sort=-v:refname").splitlines()
    if not tags:
        sys.exit("no tag v* found")
    else:
        return tags[0].removeprefix("v")


def next_version(version: str, increment: str) -> str:
    major, minor, patch = (int(part) for part in version.split("."))
    if increment == "major":
        return f"{major + 1}.0.0"
    elif increment == "minor":
        return f"{major}.{minor + 1}.0"
    else:
        return f"{major}.{minor}.{patch + 1}"


def game_version() -> str:
    match = VER_PATTERN.search(VER_PATH.read_text(encoding="utf-8"))
    if match is None:
        sys.exit(f'no line `ver = "..."` in {VER_PATH}')
    else:
        return match.group(1)


def update_links(text: str, new_version: str) -> str:
    """The README text with its download links pointing to the release files of new_version (`make dist` names)."""
    name = f"block_puzzle_v{new_version.replace('.', '-')}"
    new_text, n_links = LINK_PATTERN.subn(rf"[{name}\1](\2/download/v{new_version}/{name}", text)
    if n_links == 0:
        sys.exit(f"no download links found in {README_PATH}")
    else:
        return new_text


def check(is_main_allowed: bool) -> None:
    branch = current_branch()
    run("gh", "auth", "status")
    is_dirty = run("git", "status", "--porcelain") != ""
    has_new_commits = run("git", "rev-list", f"origin/{BASE_BRANCH}..HEAD") != ""
    if branch in MAIN_BRANCHES and not is_main_allowed:
        print(f"on branch {branch}: releases are normally made from a dedicated branch")
        sys.exit(2)
    elif not is_dirty and not has_new_commits:
        sys.exit(f"nothing to release: no uncommitted changes and no commits beyond origin/{BASE_BRANCH}")
    else:
        print(f"ok: branch {branch}")


def version(increment: str) -> None:
    old_version = latest_version()
    new_version = next_version(old_version, increment)
    text = VER_PATH.read_text(encoding="utf-8")
    game_version()  # stops if the line is missing
    readme_text = update_links(README_PATH.read_text(encoding="utf-8"), new_version)
    VER_PATH.write_text(VER_PATTERN.sub(f'ver = "{new_version}"', text, count=1), encoding="utf-8")
    README_PATH.write_text(readme_text, encoding="utf-8")
    print(f"{old_version} -> {new_version} (written into {VER_PATH.relative_to(ROOT)} and {README_PATH.name})")


def publish(new_version: str, message: str, notes: str) -> None:
    tag = f"v{new_version}"
    dist_paths = sorted(str(path.relative_to(ROOT)) for path in DIST_DIR.iterdir()) if DIST_DIR.is_dir() else []
    branch = current_branch()
    if game_version() != new_version:
        sys.exit(f"the game's version is {game_version()}, not {new_version}: run `release.py version` first")
    elif not dist_paths:
        sys.exit(f"no release files in {DIST_DIR.relative_to(ROOT)}: run `make dist` first")
    else:
        run("git", "add", "-A")
        run("git", "commit", "-m", message)
        commit = run("git", "rev-parse", "--short", "HEAD")
        run("git", "tag", "-a", tag, "-m", tag)
        run("git", "push", "-u", "origin", branch)
        run("git", "push", "origin", tag)
        if branch in MAIN_BRANCHES:
            pr_url = "(none: released from the main branch)"
        else:
            pr_url = run("gh", "pr", "create", "--base", BASE_BRANCH, "--head", branch, "--title", message,
                         "--body", notes)
            run("gh", "pr", "merge", pr_url, "--merge")  # merge commit; the branch is kept
        release_url = run("gh", "release", "create", tag, *dist_paths, "--verify-tag", "--title", tag,
                          "--notes", notes)
        run("git", "switch", BASE_BRANCH)
        run("git", "pull", "origin", BASE_BRANCH)
        merge_commit = run("git", "log", "-1", "--format=%h %s")
        print(f"commit: {commit}\ntag: {tag}\nPR: {pr_url}\n{BASE_BRANCH}: {merge_commit}\nrelease: {release_url}")


def main(args: list[str]) -> None:
    if len(args) in (1, 2) and args[0] == "check" and args[1:] in ([], ["--on-main"]):
        check(args[1:] == ["--on-main"])
    elif len(args) == 2 and args[0] == "version" and args[1] in INCREMENTS:
        version(args[1])
    elif len(args) == 4 and args[0] == "publish" and re.fullmatch(r"\d+\.\d+\.\d+", args[1]):
        publish(args[1], args[2], args[3])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
