-- tests for src/puzzles_list.lua

-- n puzzles, all with min_moves 1 (only the order and the count matter here)
function make_n_puzzles(n)
  local puzzles = {}
  for i = 1, n do
    add(puzzles, {min_moves = 1})
  end
  return puzzles
end

add_test("make_list orders by min_moves, then index", function()
  local list = make_list({{min_moves = 5}, {min_moves = 2}, {min_moves = 9}, {min_moves = 2}})
  local order = ""
  for puzzle_i in all(list.puzzle_is) do
    order = order .. puzzle_i
  end
  expect_eq(order, "2413", "order")
  expect_eq(list.sel_i, 1, "sel on fst row")
end)

add_test("move_list_sel stays inside the list", function()
  local list = make_list(make_n_puzzles(3))
  move_list_sel(list, -1)
  expect_eq(list.sel_i, 1, "up at the top")
  move_list_sel(list, puzzles_list_layout.n_rows)
  expect_eq(list.sel_i, 3, "page down: last row")
  move_list_sel(list, 1)
  expect_eq(list.sel_i, 3, "down at the bottom")
  expect_eq(list.fst_i, 1, "short list never scrolls")
end)

add_test("move_list_sel scrolls rows and pages", function()
  local list = make_list(make_n_puzzles(40))
  for k = 1, puzzles_list_layout.n_rows do
    move_list_sel(list, 1)
  end
  expect_eq(list.sel_i, puzzles_list_layout.n_rows + 1, "sel below the screen")
  expect_eq(list.fst_i, 2, "scrolled by one row")
  list.sel_i, list.fst_i = 1, 1
  move_list_sel(list, puzzles_list_layout.n_rows)
  expect_eq(list.sel_i, 19, "page down: sel")
  expect_eq(list.fst_i, 19, "page down: rows")
  move_list_sel(list, puzzles_list_layout.n_rows)
  expect_eq(list.sel_i, 37, "2nd page down: sel")
  expect_eq(list.fst_i, 23, "2nd page down: last full page")
  move_list_sel(list, -puzzles_list_layout.n_rows)
  expect_eq(list.sel_i, 19, "page up: sel")
  expect_eq(list.fst_i, 5, "page up: rows")
end)
