-- puzzles_list.lua: the puzzle list. pure logic, no drawing (puzzles_list_layout comes from draw.lua).

-- puzzle_is: puzzle indexes by min_moves, then name (the tiles in reading order). sel_i: selected tile,
-- fst_row: top row on screen.
function make_list(puzzles)
  local puzzle_is = {}
  for i = 1, #puzzles do
    local j = #puzzle_is
    while j >= 1 and is_after(puzzles[puzzle_is[j]], puzzles[i]) do
      puzzle_is[j + 1] = puzzle_is[j]
      j -= 1
    end
    puzzle_is[j + 1] = i
  end
  return {puzzle_is = puzzle_is, sel_i = 1, fst_row = 1}
end

-- p after q in the list: more min_moves, or as many and a later name
function is_after(p, q)
  if p.min_moves != q.min_moves then
    return p.min_moves > q.min_moves
  else
    return p.name > q.name
  end
end

-- d = +-1: one tile left/right (wraps across rows), d = +-n_cols: one row up/down. no tile there: stays.
function move_list_sel(list, d)
  local i = list.sel_i + d
  if i >= 1 and i <= #list.puzzle_is then
    list.sel_i = i
  end
  -- keeps the sel row on screen
  local n_cols, n_rows = puzzles_list_layout.n_cols, puzzles_list_layout.n_rows
  local sel_row = flr((list.sel_i - 1) / n_cols) + 1
  list.fst_row = mid(sel_row - n_rows + 1, list.fst_row, sel_row)
end
