-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- tests for src/puzzles_list.lua

-- n puzzles, all with min_moves 1 and names p1, p2, ... (only the count matters here)
function make_n_puzzles(n)
  local puzzles = {}
  for i = 1, n do
    add(puzzles, {min_mvs = 1, name = "p" .. i})
  end
  return puzzles
end

add_test("mk_list orders by min_moves, then name", function()
  local list = mk_list({
    {min_mvs = 5, name = "algol"},
    {min_mvs = 2, name = "vega"},
    {min_mvs = 9, name = "mira"},
    {min_mvs = 2, name = "deneb"},
    {min_mvs = 2, name = "rigel"},
  })
  local order = ""
  for puzzle_i in all(list.pzl_is) do
    order = order .. puzzle_i
  end
  expect_eq(order, "45213", "order")
  expect_eq(list.sel_i, 1, "sel on fst row")
end)

add_test("mv_list_sel moves in the grid and stays inside", function()
  local n_cols = list_lyt.n_cols
  local list = mk_list(make_n_puzzles(n_cols + 2))
  mv_list_sel(list, -1)
  expect_eq(list.sel_i, 1, "left at the fst tile")
  mv_list_sel(list, -n_cols)
  expect_eq(list.sel_i, 1, "up at the top row")
  for k = 1, n_cols do
    mv_list_sel(list, 1)
  end
  expect_eq(list.sel_i, n_cols + 1, "right wraps to the next row")
  mv_list_sel(list, -1)
  expect_eq(list.sel_i, n_cols, "left wraps to the row above")
  mv_list_sel(list, n_cols)
  expect_eq(list.sel_i, n_cols, "down without a tile below: stays")
  list.sel_i = 2
  mv_list_sel(list, n_cols)
  expect_eq(list.sel_i, n_cols + 2, "down: one row")
  mv_list_sel(list, 1)
  expect_eq(list.sel_i, n_cols + 2, "right at the lst tile")
  mv_list_sel(list, -n_cols)
  expect_eq(list.sel_i, 2, "up: one row")
  expect_eq(list.fst_row, 1, "short list never scrolls")
end)

add_test("mv_list_sel scrolls the rows", function()
  local n_cols, n_rows = list_lyt.n_cols, list_lyt.n_rows
  local list = mk_list(make_n_puzzles(n_cols * (n_rows + 3)))
  for k = 1, n_rows do
    mv_list_sel(list, n_cols)
  end
  expect_eq(list.sel_i, n_rows * n_cols + 1, "sel in the row below the screen")
  expect_eq(list.fst_row, 2, "scrolled by one row")
  mv_list_sel(list, -n_cols)
  expect_eq(list.fst_row, 2, "sel row visible: no scroll")
  for k = 1, n_rows - 1 do
    mv_list_sel(list, -n_cols)
  end
  expect_eq(list.sel_i, 1, "back at the top")
  expect_eq(list.fst_row, 1, "scrolled back")
end)

add_test("page_list pages in a circle, sel keeps its place", function()
  local n_cols, n_rows = list_lyt.n_cols, list_lyt.n_rows
  local n_tiles = n_cols * n_rows
  local list = mk_list(make_n_puzzles(3 * n_tiles))
  list.sel_i = n_cols + 2
  for page = 1, 2 do
    page_list(list)
    expect_eq(list.fst_row, page * n_rows + 1, "next page")
    expect_eq(list.sel_i, page * n_tiles + n_cols + 2, "same place")
  end
  page_list(list)
  expect_eq(list.fst_row, 1, "back at the fst page")
  expect_eq(list.sel_i, n_cols + 2, "same place on the fst page")
end)

add_test("page_list: partly filled lst page", function()
  local n_tiles = list_lyt.n_cols * list_lyt.n_rows
  local list = mk_list(make_n_puzzles(n_tiles + 2))
  list.sel_i = n_tiles
  page_list(list)
  expect_eq(list.fst_row, list_lyt.n_rows + 1, "lst page")
  expect_eq(list.sel_i, n_tiles + 2, "no tile there: lst puzzle")
  page_list(list)
  expect_eq(list.fst_row, 1, "fst page")
  expect_eq(list.sel_i, 2, "place of the lst puzzle")
end)

add_test("page_list from between two pages", function()
  local n_cols, n_rows = list_lyt.n_cols, list_lyt.n_rows
  local list = mk_list(make_n_puzzles(3 * n_cols * n_rows))
  list.fst_row, list.sel_i = 5, 4 * n_cols + 3
  page_list(list)
  expect_eq(list.fst_row, n_rows + 1, "start of the next page")
  expect_eq(list.sel_i, n_rows * n_cols + 3, "same place")
end)

add_test("page_list: a single page stays", function()
  local list = mk_list(make_n_puzzles(list_lyt.n_cols * list_lyt.n_rows))
  list.sel_i = 3
  page_list(list)
  expect_eq(list.fst_row, 1, "fst_row")
  expect_eq(list.sel_i, 3, "sel_i")
end)

add_test("tile_txt shows best/min, 2 chars each", function()
  expect_eq(tile_txt(0, 5), " -/ 5", "unsolved")
  expect_eq(tile_txt(7, 12), " 7/12", "solved")
  expect_eq(tile_txt(99, 40), "99/40", "99")
  expect_eq(tile_txt(255, 5), "99/ 5", "more than 99")
end)

add_test("mvs_txt and min_txt pad moves to 3, best and min to 2 chars", function()
  expect_eq(mvs_txt(0, 0) .. min_txt(5), "mvs:  0  bst:--  min: 5", "start, unsolved")
  expect_eq(mvs_txt(12, 14) .. min_txt(12), "mvs: 12  bst:14  min:12", "solved before")
  expect_eq(mvs_txt(123, 255) .. min_txt(40), "mvs:123  bst:99  min:40", "99 or more")
end)

add_test("tile_clr shows the progress", function()
  expect_eq(tile_clr(0, 5), clrs.tile_new, "unsolved")
  expect_eq(tile_clr(5, 5), clrs.tile_best, "best = min")
  expect_eq(tile_clr(6, 5), clrs.tile_more, "best > min")
end)

add_test("blk_clr: spec red, others by letter, repeating", function()
  expect_eq(blk_clr({blk = "$"}), 8, "spec")
  expect_eq(blk_clr({blk = "a"}), 12, "a = 1st")
  expect_eq(blk_clr({blk = "k"}), 1, "k = 11th")
  expect_eq(blk_clr({blk = "l"}), 12, "l repeats")
end)

-- the list's selection at game start. solved_is: indexes of the solved puzzles
function make_start_list(puzzles, solved_is)
  memset(save_addr, 0, #puzzles)
  for solved_i in all(solved_is) do
    save_best(solved_i, 9)
  end
  local list = mk_list(puzzles)
  sel_unsolved(list)
  memset(save_addr, 0, #puzzles)
  return list
end

add_test("sel_unsolved selects the fst unsolved puzzle in tile order", function()
  -- tile order: puzzles 3, 1, 2
  local puzzles = {{min_mvs = 5, name = "algol"}, {min_mvs = 9, name = "mira"}, {min_mvs = 2, name = "vega"}}
  expect_eq(make_start_list(puzzles, {}).sel_i, 1, "none solved: fst tile")
  expect_eq(make_start_list(puzzles, {1}).sel_i, 1, "fst puzzle is not the fst tile")
  expect_eq(make_start_list(puzzles, {3}).sel_i, 2, "fst tile solved")
  expect_eq(make_start_list(puzzles, {3, 2}).sel_i, 2, "gap between solved tiles")
  expect_eq(make_start_list(puzzles, {1, 2, 3}).sel_i, 1, "all solved: fst tile")
end)

add_test("sel_unsolved scrolls to the selected row", function()
  local n_cols, n_rows = list_lyt.n_cols, list_lyt.n_rows
  local n_tiles = n_cols * n_rows
  local puzzles = make_n_puzzles(n_tiles + n_cols)
  -- solves the tiles of the fst screen
  local solved_is = {}
  for i, puzzle_i in ipairs(mk_list(puzzles).pzl_is) do
    if i <= n_tiles then add(solved_is, puzzle_i) end
  end
  local list = make_start_list(puzzles, solved_is)
  expect_eq(list.sel_i, n_tiles + 1, "fst tile below the screen")
  expect_eq(list.fst_row, 2, "scrolled by one row")
end)
