-- tests for src/save.lua. no cartdata call: the pokes are not saved, the real save file stays untouched.

add_test("mark_solved sets 255, keeps a best", function()
  poke(save_addr, 0)
  poke(save_addr + 1, 7)
  mark_solved(1)
  expect_eq(peek(save_addr), 255, "puzzle 1 solved")
  mark_solved(2)
  expect_eq(peek(save_addr + 1), 7, "puzzle 2 keeps its best")
end)
