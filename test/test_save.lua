-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- tests for src/save.lua. no cartdata call: the pokes are not saved, the real save file stays untouched.

add_test("save_best stores the fst count and new bests", function()
  poke(save_addr, 0)
  save_best(1, 9)
  expect_eq(load_best(1), 9, "fst solve")
  save_best(1, 12)
  expect_eq(load_best(1), 9, "more moves: kept")
  save_best(1, 7)
  expect_eq(load_best(1), 7, "fewer moves: new best")
end)

add_test("save_best caps at 255", function()
  poke(save_addr, 0)
  save_best(1, 300)
  expect_eq(load_best(1), 255, "300 -> 255")
  save_best(1, 254)
  expect_eq(load_best(1), 254, "255 replaced by a smaller count")
end)

add_test("check_set deletes the records of another puzzle set", function()
  poke(save_addr, 9)
  poke(set_addr, pzl_set + 1)
  save_tag(max_pzls, 2)
  check_set()
  expect_eq(load_best(1), 0, "other set: deleted")
  expect_eq(load_tag(max_pzls), 0, "other set: tags deleted")
  expect_eq(peek(set_addr), pzl_set, "set stored")
  poke(save_addr, 9)
  check_set()
  expect_eq(load_best(1), 9, "same set: kept")
end)

add_test("save_tag: each puzzle has its own tag", function()
  memset(tags_addr, 0, set_addr - tags_addr)
  for puzzle_i = 1, max_pzls do
    save_tag(puzzle_i, puzzle_i % 3)
  end
  local n_wrong = 0
  for puzzle_i = 1, max_pzls do
    if load_tag(puzzle_i) != puzzle_i % 3 then
      n_wrong += 1
    end
  end
  expect_eq(n_wrong, 0, "all tags as saved")
  save_tag(2, 1)
  expect_eq(load_tag(2), 1, "pink -> blue")
  save_tag(2, 0)
  expect_eq(load_tag(2), 0, "untagged")
  expect_eq(load_tag(1), 1, "neighbour before: kept")
  expect_eq(load_tag(4), 1, "neighbour after: kept")
  memset(tags_addr, 0, set_addr - tags_addr)
end)

add_test("tags, best counts and the puzzle set don't overlap", function()
  poke(set_addr, pzl_set)
  poke(save_addr + max_pzls - 1, 0)
  save_tag(1, 2)
  save_tag(max_pzls, 2)
  expect_eq(load_best(max_pzls), 0, "lst best count")
  expect_eq(peek(set_addr), pzl_set, "puzzle set")
  save_best(max_pzls, 255)
  expect_eq(load_tag(1), 2, "fst tag")
  poke(save_addr + max_pzls - 1, 0)
  memset(tags_addr, 0, set_addr - tags_addr)
end)
