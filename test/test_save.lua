-- tests for src/save.lua. no cartdata call: the pokes are not saved, the real save file stays untouched.

add_test("save_best stores the fst count and new bests", function()
  poke(save_addr, 0)
  save_best(1, 9)
  expect_eq(get_best(1), 9, "fst solve")
  save_best(1, 12)
  expect_eq(get_best(1), 9, "more moves: kept")
  save_best(1, 7)
  expect_eq(get_best(1), 7, "fewer moves: new best")
end)

add_test("save_best caps at 255", function()
  poke(save_addr, 0)
  save_best(1, 300)
  expect_eq(get_best(1), 255, "300 -> 255")
  save_best(1, 254)
  expect_eq(get_best(1), 254, "255 replaced by a smaller count")
end)
