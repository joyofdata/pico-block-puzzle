# PICO-8 project tasks: make build | run | test | test-tools | check-puzzles | lint | count | check-all
PICO8 ?= $(HOME)/programs/pico-8/pico8
SHRINKO8 ?= shrinko8
CART := block_puzzle.p8
BUILD_CART := build/block_puzzle.p8
TEST_TIMEOUT := 10

.PHONY: build run test test-tools check-puzzles lint count check-all

# Build the playable cart: the source cart with each #include replaced by the file's code in a code tab of its own.
# The build cart is a generated artefact (not versioned): never edit its code in PICO-8, edit src/ and rebuild.
build: $(BUILD_CART)

$(BUILD_CART): $(CART) $(wildcard src/*.lua) tools/build_cart.py
	python3 tools/build_cart.py $(CART) $(BUILD_CART)

# Build, then open the build cart in a PICO-8 window. After editing src/, quit PICO-8 and run this again.
run: $(BUILD_CART)
	$(PICO8) -windowed 1 -run $(CURDIR)/$(BUILD_CART)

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

# Static checks: undefined/unused variables, accidental globals.
lint:
	$(SHRINKO8) $(CART) --lint

# Tokens (max 8192), characters and compressed size (max 15360 bytes) of the cart incl. includes.
count:
	$(SHRINKO8) $(CART) --count

check-all: test test-tools check-puzzles lint count
