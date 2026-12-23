# (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
# PICO-8 project tasks (README.md "Development"): build, run, dist, test, test-tools, check-puzzles, check-lines, lint,
# count, check-all
PICO8 ?= $(HOME)/programs/pico-8/pico8
SHRINKO8 ?= shrinko8
CART := block_puzzle.p8
BUILD_CART := build/block_puzzle.p8
TEST_TIMEOUT := 10
MAX_LINE := 64
DIST_DIR := build/dist
# Base name of the release files, with the game's version: block_puzzle_v1-2-0
VER := $(shell sed -n 's/^ver = "\([^"]*\)".*/\1/p' src/main.lua)
NAME := block_puzzle_v$(subst .,-,$(VER))

.PHONY: build run dist test test-tools check-puzzles check-lines lint count check-all

# Build the playable cart: the source cart with each #include replaced by the file's code in a code tab of its own.
# The build cart is a generated artefact (not versioned): never edit its code in PICO-8, edit src/ and rebuild.
build: $(BUILD_CART)

$(BUILD_CART): $(CART) $(wildcard src/*.lua) tools/build_cart.py
	python3 tools/build_cart.py $(CART) $(BUILD_CART)

# Build, then open the build cart in a PICO-8 window. After editing src/, quit PICO-8 and run this again.
run: $(BUILD_CART)
	$(PICO8) -windowed 1 -run $(CURDIR)/$(BUILD_CART)

# Release files in build/dist (the release skill uploads them): the build cart, .p8.png, HTML (zipped folder) and
# one zip per platform (Windows, Linux, Mac, Raspberry Pi), all named $(NAME)*. HTML and binaries
# need the label image in $(CART) (captured in the source cart, see README.md "Development"). PICO-8's export exits
# with 0 even on failure, so each output is checked.
dist: $(BUILD_CART)
	@test -n "$(VER)" || { echo 'no line `ver = "..."` in src/main.lua'; exit 1; }
	rm -rf $(DIST_DIR) && mkdir -p $(DIST_DIR) && cp $(BUILD_CART) $(DIST_DIR)/$(NAME).p8
	cd $(DIST_DIR) && $(PICO8) $(NAME).p8 -export $(NAME).p8.png && test -s $(NAME).p8.png
	cd $(DIST_DIR) && $(PICO8) $(NAME).p8 -export "-f $(NAME).html" && test -s $(NAME)_html/index.html \
	  && zip -qr $(NAME)_html.zip $(NAME)_html && rm -r $(NAME)_html
	cd $(DIST_DIR) && $(PICO8) $(NAME).p8 -export $(NAME).bin \
	  && for p in windows linux osx raspi; do mv $(NAME).bin/$(NAME)_$$p.zip . || exit 1; done && rm -r $(NAME).bin
	ls -l $(DIST_DIR)

# Run the logic tests headless. A syntax error makes PICO-8 hang, so a timeout is applied.
test:
	@out=$$(cd test && timeout $(TEST_TIMEOUT) $(PICO8) -x test.p8 2>&1); status=$$?; \
	echo "$$out"; \
	if [ $$status -eq 124 ]; then echo "TIMEOUT: syntax error (see above) or missing stop()"; exit 1; fi; \
	echo "$$out" | grep -q '^result: pass$$'

# Tests of the puzzle generation toolset (tools/cluster_analysis.py, generate_puzzles.py, puzzle_pool.py).
test-tools:
	python3 tools/test_puzzle_generation.py

# Checks the minimum stored with each puzzle against the solver, and the names (valid, unique).
check-puzzles:
	python3 tools/solve.py --check src/puzzles.lua

# Game code lines of at most MAX_LINE characters (README.md "Code"): lists the longer ones and fails.
check-lines:
	@if LC_ALL=C.UTF-8 grep -nE '^.{$(MAX_LINE)}.' src/*.lua; then echo "lines over $(MAX_LINE) chars"; exit 1; fi

# Static checks: undefined/unused variables, accidental globals.
lint:
	$(SHRINKO8) $(CART) --lint

# Tokens (max 8192), characters and compressed size (max 15360 bytes) of the cart incl. includes.
count:
	$(SHRINKO8) $(CART) --count

check-all: test test-tools check-puzzles check-lines lint count
