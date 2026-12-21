-- board.lua

function make_brd(puzzle)
  local blx = {}
  for blk in all(puzzle.blx) do
    add(blx, {
      col = blk.col,
      row = blk.row,
      len = blk.len,
      orient = blk.orient,
      blk = blk.blk,
    })
  end
  -- lst_blk, lst_d: the current move's blk and direction
  return {size = puzzle.size, blx = blx, sel_blk = nil, n_moves = 0, lst_blk = nil, lst_d = 0}
end

function is_inside(brd, col, row)
  return col >= 1 and col <= brd.size and row >= 1 and row <= brd.size
end

function covers(blk, col, row)
  if blk.orient == "H" then
    return row == blk.row and col >= blk.col and col < blk.col + blk.len
  else
    return col == blk.col and row >= blk.row and row < blk.row + blk.len
  end
end

-- returns the blk on that cell, or nil when the cell is empty
function get_blk_at(brd, col, row)
  for blk in all(brd.blx) do
    if covers(blk, col, row) then
      return blk
    end
  end
  return nil
end

function get_spec_blk(brd)
  for blk in all(brd.blx) do
    if blk.blk == "$" then
      return blk
    end
  end
  return nil
end

function can_move(brd, blk, d)
  -- the cell the blk's leading end moves onto
  local offset = d > 0 and blk.len or -1
  local col, row = blk.col, blk.row
  if blk.orient == "H" then
    col += offset
  else
    row += offset
  end
  if is_inside(brd, col, row) then
    return get_blk_at(brd, col, row) == nil
  else
    -- only the spec blk may leave, through the exit (always on its +1 side)
    return blk.blk == "$" and d > 0
  end
end

function is_movable(brd, blk)
  return can_move(brd, blk, -1) or can_move(brd, blk, 1)
end

-- solved when the spec blk has fully left the brd
function is_solved(brd)
  local spec_blk = get_spec_blk(brd)
  return not is_inside(brd, spec_blk.col, spec_blk.row)
end

-- a step of another blk or in another direction starts a new move
function move_blk(brd, blk, d)
  if blk != brd.lst_blk or d != brd.lst_d then
    brd.n_moves += 1
    brd.lst_blk, brd.lst_d = blk, d
  end
  if blk.orient == "H" then
    blk.col += d
  else
    blk.row += d
  end
  sort_blx(brd)
end

-- insertion sort by top-left cell in reading order
function sort_blx(brd)
  local blx, size = brd.blx, brd.size
  for i = 2, #blx do
    local blk = blx[i]
    local index = (blk.row - 1) * size + blk.col
    local j = i - 1
    while j >= 1 and (blx[j].row - 1) * size + blx[j].col > index do
      blx[j + 1] = blx[j]
      j -= 1
    end
    blx[j + 1] = blk
  end
end

-- selects the next movable blk of that orientation after the sel, wrapping around; none movable: the sel stays.
-- brd.blx is sorted. ends the current move.
function select_next(brd, orient)
  brd.lst_blk = nil
  local is_after_sel = brd.sel_blk == nil
  local fst_blk = nil
  for blk in all(brd.blx) do
    if blk.orient == orient and is_movable(brd, blk) then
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
