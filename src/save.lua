-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- save.lua

save_addr = 0x5e00
max_pzls = 204
tags_addr = save_addr + max_pzls -- 4 per byte
set_addr = 0x5eff
pzl_set = 3 -- raise when pzls are replaced

function init_save(n_pzls)
  assert(n_pzls <= max_pzls, "too many puzzles")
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

-- byte and bit position of a pzl's tag
function tag_pos(pzl_i)
  local i = pzl_i - 1
  return tags_addr + i \ 4, i % 4 * 2
end

-- 0: none, else idx in clrs.tags
function load_tag(pzl_i)
  local addr, bit_i = tag_pos(pzl_i)
  return (peek(addr) >> bit_i) & 3
end

function save_tag(pzl_i, tag)
  local addr, bit_i = tag_pos(pzl_i)
  local others = peek(addr) & ~(3 << bit_i)
  poke(addr, others | (tag << bit_i))
end
