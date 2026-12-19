pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- headless test runner: make test
#include testlib.lua
#include ../src/puzzle.lua
#include ../src/board.lua
#include test_puzzle.lua
#include test_board.lua
run_tests()
