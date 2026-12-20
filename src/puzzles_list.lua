-- puzzles_list.lua: the puzzle list. pure logic, no drawing (puzzles_list_layout comes from draw.lua).

-- puzzle_is: puzzle indexes by min_moves, then index. sel_i: selected row, fst_i: top row on screen.
function make_list(puzzles)
  local puzzle_is = {}
  for i = 1, #puzzles do
    local j = #puzzle_is
    while j >= 1 and puzzles[puzzle_is[j]].min_moves > puzzles[i].min_moves do
      puzzle_is[j + 1] = puzzle_is[j]
      j -= 1
    end
    puzzle_is[j + 1] = i
  end
  return {puzzle_is = puzzle_is, sel_i = 1, fst_i = 1}
end

-- d = +-1: one row, d = +-puzzles_list_layout.n_rows: one page (the rows on screen scroll with it)
function move_list_sel(list, d)
  local n_puzzle_is = #list.puzzle_is
  list.sel_i = mid(1, list.sel_i + d, n_puzzle_is)
  if abs(d) > 1 then
    list.fst_i = mid(1, list.fst_i + d, max(1, n_puzzle_is - puzzles_list_layout.n_rows + 1))
  end
  -- keeps the sel on screen
  list.fst_i = mid(list.sel_i - puzzles_list_layout.n_rows + 1, list.fst_i, list.sel_i)
end
