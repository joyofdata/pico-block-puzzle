-- tests for src/puzzles_list.lua

-- n puzzles, all with min_moves 1 and names p1, p2, ... (only the count matters here)
function make_n_puzzles(n)
  local puzzles = {}
  for i = 1, n do
    add(puzzles, {min_moves = 1, name = "p" .. i})
  end
  return puzzles
end

add_test("make_list orders by min_moves, then name", function()
  local list = make_list({
    {min_moves = 5, name = "algol"},
    {min_moves = 2, name = "vega"},
    {min_moves = 9, name = "mira"},
    {min_moves = 2, name = "deneb"},
    {min_moves = 2, name = "rigel"},
  })
  local order = ""
  for puzzle_i in all(list.puzzle_is) do
    order = order .. puzzle_i
  end
  expect_eq(order, "45213", "order")
  expect_eq(list.sel_i, 1, "sel on fst row")
end)

add_test("move_list_sel moves in the grid and stays inside", function()
  local n_cols = puzzles_list_layout.n_cols
  local list = make_list(make_n_puzzles(n_cols + 2))
  move_list_sel(list, -1)
  expect_eq(list.sel_i, 1, "left at the fst tile")
  move_list_sel(list, -n_cols)
  expect_eq(list.sel_i, 1, "up at the top row")
  for k = 1, n_cols do
    move_list_sel(list, 1)
  end
  expect_eq(list.sel_i, n_cols + 1, "right wraps to the next row")
  move_list_sel(list, -1)
  expect_eq(list.sel_i, n_cols, "left wraps to the row above")
  move_list_sel(list, n_cols)
  expect_eq(list.sel_i, n_cols, "down without a tile below: stays")
  list.sel_i = 2
  move_list_sel(list, n_cols)
  expect_eq(list.sel_i, n_cols + 2, "down: one row")
  move_list_sel(list, 1)
  expect_eq(list.sel_i, n_cols + 2, "right at the lst tile")
  move_list_sel(list, -n_cols)
  expect_eq(list.sel_i, 2, "up: one row")
  expect_eq(list.fst_row, 1, "short list never scrolls")
end)

add_test("move_list_sel scrolls the rows", function()
  local n_cols, n_rows = puzzles_list_layout.n_cols, puzzles_list_layout.n_rows
  local list = make_list(make_n_puzzles(n_cols * (n_rows + 3)))
  for k = 1, n_rows do
    move_list_sel(list, n_cols)
  end
  expect_eq(list.sel_i, n_rows * n_cols + 1, "sel in the row below the screen")
  expect_eq(list.fst_row, 2, "scrolled by one row")
  move_list_sel(list, -n_cols)
  expect_eq(list.fst_row, 2, "sel row visible: no scroll")
  for k = 1, n_rows - 1 do
    move_list_sel(list, -n_cols)
  end
  expect_eq(list.sel_i, 1, "back at the top")
  expect_eq(list.fst_row, 1, "scrolled back")
end)

add_test("tile_text shows best/min, 2 chars each", function()
  expect_eq(tile_text(0, 5), " -/ 5", "unsolved")
  expect_eq(tile_text(7, 12), " 7/12", "solved")
  expect_eq(tile_text(99, 40), "99/40", "99")
  expect_eq(tile_text(255, 5), "99/ 5", "more than 99")
end)

add_test("moves_text and min_text pad moves to 3, best and min to 2 chars", function()
  expect_eq(moves_text(0, 0) .. min_text(5), "mvs:  0  bst:--  min: 5", "start, unsolved")
  expect_eq(moves_text(12, 14) .. min_text(12), "mvs: 12  bst:14  min:12", "solved before")
  expect_eq(moves_text(123, 255) .. min_text(40), "mvs:123  bst:99  min:40", "99 or more")
end)

add_test("tile_clr shows the progress", function()
  expect_eq(tile_clr(0, 5), clrs.tile_new, "unsolved")
  expect_eq(tile_clr(5, 5), clrs.tile_best, "best = min")
  expect_eq(tile_clr(6, 5), clrs.tile_more, "best > min")
end)

add_test("blk_color: spec red, others by letter, repeating", function()
  expect_eq(blk_color({blk = "$"}), 8, "spec")
  expect_eq(blk_color({blk = "a"}), 12, "a = 1st")
  expect_eq(blk_color({blk = "k"}), 1, "k = 11th")
  expect_eq(blk_color({blk = "l"}), 12, "l repeats")
end)
