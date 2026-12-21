-- save.lua: 1 byte per puzzle in the persistent cart data (see README.md):
-- 0 = unsolved, 1..254 = best move count, 255 = 255 or more.
-- the last byte holds the puzzle set the records belong to.

save_addr = 0x5e00
set_addr = 0x5eff
puzzle_set = 1 -- raise when puzzles are replaced

function init_save(n_puzzles)
  assert(n_puzzles <= 255, "more than 255 puzzles")
  cartdata("raffael_block_puzzle")
  check_set()
end

-- records of another puzzle set are deleted
function check_set()
  if peek(set_addr) != puzzle_set then
    memset(save_addr, 0, set_addr - save_addr)
    poke(set_addr, puzzle_set)
  end
end

function get_best(puzzle_i)
  return peek(save_addr + puzzle_i - 1)
end

-- saves n_moves if the puzzle was unsolved or n_moves is a new best
function save_best(puzzle_i, n_moves)
  local best, v = get_best(puzzle_i), min(n_moves, 255)
  if best == 0 or v < best then
    poke(save_addr + puzzle_i - 1, v)
  end
end
