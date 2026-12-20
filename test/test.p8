pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
-- headless test runner: make test
#include testlib.lua
#include ../src/puzzle.lua
#include ../src/board.lua
#include ../src/save.lua
#include test_puzzle.lua
#include test_board.lua
#include test_save.lua
run_tests()
