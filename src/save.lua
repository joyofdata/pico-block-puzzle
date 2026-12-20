-- save.lua: 1 byte per puzzle in the persistent cart data (see README.md): 0 = unsolved, 255 = solved

save_addr = 0x5e00

function init_save(n_puzzles)
  assert(n_puzzles <= 256, "more than 256 puzzles")
  cartdata("raffael_block_puzzle")
end

function mark_solved(puzzle_i)
  local addr = save_addr + puzzle_i - 1
  if peek(addr) == 0 then
    poke(addr, 255)
  end
end
