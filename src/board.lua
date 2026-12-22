-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- board.lua

function mk_brd(pzl)
  local blx = {}
  for blk in all(pzl.blx) do
    add(blx, {
      col = blk.col,
      row = blk.row,
      len = blk.len,
      orient = blk.orient,
      blk = blk.blk,
    })
  end
  return {
    sz = pzl.sz,
    blx = blx,
    sel_blk = nil,
    n_mvs = 0,
    -- the current mv's blk and direction
    lst_blk = nil,
    lst_d = 0,
  }
end

function is_inside(brd, col, row)
  return col >= 1 and col <= brd.sz
    and row >= 1 and row <= brd.sz
end

function covers(blk, col, row)
  if blk.orient == "H" then
    return row == blk.row
      and col >= blk.col and col < blk.col + blk.len
  else
    return col == blk.col
      and row >= blk.row and row < blk.row + blk.len
  end
end

-- nil: empty cl
function blk_at(brd, col, row)
  for blk in all(brd.blx) do
    if covers(blk, col, row) then
      return blk
    end
  end
  return nil
end

function spec_blk(brd)
  for blk in all(brd.blx) do
    if blk.blk == "$" then
      return blk
    end
  end
  return nil
end

function can_mv(brd, blk, d)
  -- the cl the blk's leading end moves onto
  local offset = d > 0 and blk.len or -1
  local col, row = blk.col, blk.row
  if blk.orient == "H" then
    col += offset
  else
    row += offset
  end
  if is_inside(brd, col, row) then
    return blk_at(brd, col, row) == nil
  else
    -- only the spec blk leaves, through the exit (+1 side)
    return blk.blk == "$" and d > 0
  end
end

function is_mvable(brd, blk)
  return can_mv(brd, blk, -1) or can_mv(brd, blk, 1)
end

function is_solved(brd)
  local spec = spec_blk(brd)
  return not is_inside(brd, spec.col, spec.row)
end

-- another blk or direction starts a new mv
function mv_blk(brd, blk, d)
  if blk != brd.lst_blk or d != brd.lst_d then
    brd.n_mvs += 1
    brd.lst_blk, brd.lst_d = blk, d
  end
  if blk.orient == "H" then
    blk.col += d
  else
    blk.row += d
  end
  sort_blx(brd)
end

-- insertion sort by top-left cl, reading order
function sort_blx(brd)
  local blx, sz = brd.blx, brd.sz
  for i = 2, #blx do
    local blk = blx[i]
    local idx = (blk.row - 1) * sz + blk.col
    local j = i - 1
    while j >= 1
      and (blx[j].row - 1) * sz + blx[j].col > idx do
      blx[j + 1] = blx[j]
      j -= 1
    end
    blx[j + 1] = blk
  end
end

-- next mvable blk of that orient after the sel, wrapping;
-- none: the sel stays. ends the current mv.
function select_next(brd, orient)
  brd.lst_blk = nil
  local is_after_sel = brd.sel_blk == nil
  local fst_blk = nil
  for blk in all(brd.blx) do
    if blk.orient == orient and is_mvable(brd, blk) then
      if is_after_sel then
        brd.sel_blk = blk
        return
      end
      fst_blk = fst_blk or blk
    end
    if blk == brd.sel_blk then
      is_after_sel = true
    end
  end
  brd.sel_blk = fst_blk or brd.sel_blk
end
