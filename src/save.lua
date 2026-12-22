-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- save.lua

save_addr = 0x5e00
set_addr = 0x5eff
pzl_set = 2 -- raise when pzls are replaced

function init_save(n_pzls)
  assert(n_pzls <= 255, "more than 255 puzzles")
  cartdata("raffael_block_puzzle")
  check_set()
end

-- another pzl set: deletes its records
function check_set()
  if peek(set_addr) != pzl_set then
    memset(save_addr, 0, set_addr - save_addr)
    poke(set_addr, pzl_set)
  end
end

-- 0: unsolved
function load_best(pzl_i)
  return peek(save_addr + pzl_i - 1)
end

-- saved if unsolved or a new best
function save_best(pzl_i, n_mvs)
  local best, v = load_best(pzl_i), min(n_mvs, 255)
  if best == 0 or v < best then
    poke(save_addr + pzl_i - 1, v)
  end
end
