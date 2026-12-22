#!/usr/bin/env python3
# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
"""Builds the playable cart: copies the source cart and replaces each `#include` line in its code with the included
file's code, placed in a code tab of its own, indented with 1 space per level instead of 2 (PICO-8 convention).
Everything else (header, title comment, label, later sprites/sfx sections) is copied unchanged.

usage: build_cart.py <source cart> <output cart>
"""

import sys
from pathlib import Path

TAB_SEPARATOR = "-->8"  # a line that starts the next code tab in a .p8 file


def halve_indent(line: str) -> str:
    """2 leading spaces per level become 1. (Rows of multi-line strings, e.g. puzzle grids, start without spaces.)"""
    code = line.lstrip(" ")
    return " " * ((len(line) - len(code)) // 2) + code


def build_cart(source_path: Path, output_path: Path) -> None:
    output_lines = []
    is_in_code = False
    for line in source_path.read_text(encoding="utf-8").splitlines():
        if line.startswith("__") and line.endswith("__"):  # section header like __lua__ or __gfx__
            is_in_code = line == "__lua__"
            output_lines.append(line)
        elif is_in_code and line.startswith("#include "):
            include_path = source_path.parent / line.removeprefix("#include ").strip()
            output_lines.append(TAB_SEPARATOR)
            code_lines = include_path.read_text(encoding="utf-8").splitlines()
            output_lines.extend(halve_indent(code_line) for code_line in code_lines)
        else:
            output_lines.append(line)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text("\n".join(output_lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    build_cart(Path(sys.argv[1]), Path(sys.argv[2]))
