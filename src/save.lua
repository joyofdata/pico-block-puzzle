-- save.lua: 1 byte per puzzle in the persistent cart data (see README.md):
-- 0 = unsolved, 1..254 = best move count, 255 = 255 or more

save_addr = 0x5e00

function init_save(n_puzzles)
  assert(n_puzzles <= 256, "more than 256 puzzles")
  cartdata("raffael_block_puzzle")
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
