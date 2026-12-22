-- tests for src/board.lua (uses sample_text from test_puzzle.lua)
-- sample: a v col1 row1-2 | d v col4 row2-3 | $ h row3 col2-3 | b h row4 col1-3 | e v col5 row4-5

function make_sample_brd()
  return make_brd(parse_puzzle(sample_text))
end

add_test("brd starts with nothing sel", function()
  expect_eq(make_sample_brd().sel_blk, nil, "no sel")
end)

add_test("make_brd copies blx", function()
  local puzzle = parse_puzzle(sample_text)
  local brd = make_brd(puzzle)
  move_blk(brd, brd.blx[1], 1)
  expect_eq(puzzle.blx[1].row, 1, "puzzle unchanged after moving a brd blk")
end)

add_test("can_move checks edges and other blx", function()
  local brd = make_sample_brd()
  local a, spec, b, e = get_blk_at(brd, 1, 1), get_blk_at(brd, 2, 3), get_blk_at(brd, 1, 4),
    get_blk_at(brd, 5, 4)
  expect_eq(can_move(brd, a, -1), false, "a up: brd edge")
  expect_eq(can_move(brd, a, 1), true, "a down: free")
  expect_eq(can_move(brd, spec, -1), true, "$ left: free")
  expect_eq(can_move(brd, spec, 1), false, "$ right: blocked by d")
  expect_eq(can_move(brd, b, -1), false, "b left: brd edge")
  expect_eq(can_move(brd, b, 1), true, "b right: free")
  expect_eq(can_move(brd, e, -1), true, "e up: free")
  expect_eq(can_move(brd, e, 1), false, "e down: brd edge")
end)

add_test("move_blk moves one cell", function()
  local brd = make_sample_brd()
  local spec = get_blk_at(brd, 2, 3)
  move_blk(brd, spec, -1)
  expect_eq(get_blk_at(brd, 1, 3), spec, "$ now covers col 1")
  expect_eq(get_blk_at(brd, 3, 3), nil, "col 3 now empty")
end)

add_test("select_next cycles one orientation in reading order", function()
  local brd = make_sample_brd()
  local a, d, spec, b, e = get_blk_at(brd, 1, 1), get_blk_at(brd, 4, 2), get_blk_at(brd, 2, 3),
    get_blk_at(brd, 1, 4), get_blk_at(brd, 5, 4)
  select_next(brd, "H")
  expect_eq(brd.sel_blk, spec, "x 1: $")
  select_next(brd, "H")
  expect_eq(brd.sel_blk, b, "x 2: b")
  select_next(brd, "H")
  expect_eq(brd.sel_blk, spec, "x 3: wraps to $")
  brd.sel_blk = nil
  select_next(brd, "V")
  expect_eq(brd.sel_blk, a, "o 1: a")
  select_next(brd, "V")
  expect_eq(brd.sel_blk, d, "o 2: d")
  select_next(brd, "V")
  expect_eq(brd.sel_blk, e, "o 3: e")
  select_next(brd, "V")
  expect_eq(brd.sel_blk, a, "o 4: wraps to a")
end)

add_test("select_next continues from a blk of the other orientation", function()
  local brd = make_sample_brd()
  brd.sel_blk = get_blk_at(brd, 2, 3)  -- $, h
  select_next(brd, "V")
  expect_eq(brd.sel_blk, get_blk_at(brd, 5, 4), "o after $: e (next v after $)")
end)

add_test("select_next uses current positions", function()
  local brd = make_sample_brd()
  local a, d, e = get_blk_at(brd, 1, 1), get_blk_at(brd, 4, 2), get_blk_at(brd, 5, 4)
  for i = 1, 3 do
    move_blk(brd, e, -1)  -- e moves to rows 1-2, now before d in reading order
  end
  brd.sel_blk = a
  select_next(brd, "V")
  expect_eq(brd.sel_blk, e, "after a comes e now")
  select_next(brd, "V")
  expect_eq(brd.sel_blk, d, "then d")
end)

-- a, b: h, d, e: v, all stuck; $ and f can move
stuck_text = [[
1 mira
aabbb
....d
.$$.d
f...e
f...e
]]

add_test("select_next skips blx that can't move", function()
  local brd = make_brd(parse_puzzle(stuck_text))
  local spec, f = get_blk_at(brd, 2, 3), get_blk_at(brd, 1, 4)
  select_next(brd, "H")
  expect_eq(brd.sel_blk, spec, "x 1: $ (a, b skipped)")
  select_next(brd, "H")
  expect_eq(brd.sel_blk, spec, "x 2: still $")
  select_next(brd, "V")
  expect_eq(brd.sel_blk, f, "o 1: f (d, e skipped)")
  select_next(brd, "V")
  expect_eq(brd.sel_blk, f, "o 2: still f")
end)

add_test("select_next keeps the sel when no blk can move", function()
  local brd = make_brd(parse_puzzle(stuck_text))
  local spec = get_blk_at(brd, 2, 3)
  move_blk(brd, spec, -1)  -- $ blocks f
  brd.sel_blk = spec
  select_next(brd, "V")
  expect_eq(brd.sel_blk, spec, "o: no v blk can move")
end)

add_test("only the spec blk leaves, through the exit", function()
  local brd = make_sample_brd()
  local d, spec, b = get_blk_at(brd, 4, 2), get_blk_at(brd, 2, 3), get_blk_at(brd, 1, 4)
  move_blk(brd, d, -1)  -- d to rows 1-2, frees row 3
  move_blk(brd, spec, 1)
  move_blk(brd, spec, 1)  -- $ at cols 4-5, the right edge
  expect_eq(can_move(brd, spec, 1), true, "$ right: exit")
  move_blk(brd, spec, 1)
  expect_eq(is_solved(brd), false, "half out: not solved")
  move_blk(brd, spec, 1)
  expect_eq(is_solved(brd), true, "fully out: solved")
  move_blk(brd, b, 1)
  move_blk(brd, b, 1)  -- b at cols 3-5, the right edge
  expect_eq(can_move(brd, b, 1), false, "b right: only $ leaves")
end)

add_test("spec blk leaves only on the exit side", function()
  local brd = make_sample_brd()
  local spec = get_blk_at(brd, 2, 3)
  move_blk(brd, spec, -1)  -- $ at cols 1-2, the left edge
  expect_eq(can_move(brd, spec, -1), false, "$ left: brd edge")
end)

add_test("v spec blk leaves through the bottom", function()
  local brd = make_brd(parse_puzzle([[
1 deneb
..$..
..$..
.....
.....
.....
]]))
  local spec = get_spec_blk(brd)
  expect_eq(can_move(brd, spec, -1), false, "$ up: brd edge")
  for i = 1, 4 do
    move_blk(brd, spec, 1)  -- to rows 5-6
  end
  expect_eq(is_solved(brd), false, "half out: not solved")
  expect_eq(can_move(brd, spec, 1), true, "$ down: exit")
  move_blk(brd, spec, 1)
  expect_eq(is_solved(brd), true, "fully out: solved")
end)

add_test("steps of one blk in one direction are one move", function()
  local brd = make_sample_brd()
  local spec, b = get_blk_at(brd, 2, 3), get_blk_at(brd, 1, 4)
  expect_eq(brd.n_moves, 0, "start")
  move_blk(brd, b, 1)
  move_blk(brd, b, 1)
  expect_eq(brd.n_moves, 1, "b right twice: 1")
  move_blk(brd, b, -1)
  expect_eq(brd.n_moves, 2, "b back: 2")
  move_blk(brd, spec, -1)
  expect_eq(brd.n_moves, 3, "another blk: 3")
  move_blk(brd, b, -1)
  expect_eq(brd.n_moves, 4, "b again, same direction as before $: 4")
end)

add_test("a sel press ends the move", function()
  local brd = make_sample_brd()
  local b = get_blk_at(brd, 1, 4)
  move_blk(brd, b, 1)
  select_next(brd, "H")
  move_blk(brd, b, 1)
  expect_eq(brd.n_moves, 2, "x between two steps: 2")
end)
