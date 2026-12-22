pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- headless test runner: make test
#include testlib.lua
#include ../src/puzzle.lua
#include ../src/board.lua
#include ../src/draw.lua
#include ../src/save.lua
#include ../src/puzzles_list.lua
#include test_puzzle.lua
#include test_board.lua
#include test_save.lua
#include test_puzzles_list.lua
run_tests()
