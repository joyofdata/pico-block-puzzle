-- tests for src/puzzle.lua

-- 5x5 sample with min_moves 2, name vega, blx in reading order: a, d, $, b, e
sample_text = [[
2 vega
a....
a..d.
.$$d.
bbb.e
....e
]]

-- the sample without its header line "2 vega"
grid_text = sub(sample_text, 8)

add_test("parse reads size and blx", function()
  local puzzle = parse_puzzle(sample_text)
  expect_eq(puzzle.size, 5, "size")
  expect_eq(#puzzle.blx, 5, "number of blx")
end)

add_test("parse finds blk position, len and orientation", function()
  local blx = parse_puzzle(sample_text).blx
  local a, d, spec, b = blx[1], blx[2], blx[3], blx[4]
  expect_eq(a.blk, "a", "fst blk is a")
  expect_eq(a.col, 1, "a col")
  expect_eq(a.row, 1, "a row")
  expect_eq(a.len, 2, "a len")
  expect_eq(a.orient, "V", "a v")
  expect_eq(d.col, 4, "d col")
  expect_eq(d.row, 2, "d row")
  expect_eq(spec.blk, "$", "$ is spec")
  expect_eq(spec.orient, "H", "$ h")
  expect_eq(spec.col, 2, "$ col")
  expect_eq(b.len, 3, "b len")
end)

add_test("parse_puzzles parses each text", function()
  local puzzles = parse_puzzles({sample_text, "2 mira\n" .. grid_text})
  expect_eq(#puzzles, 2, "two puzzles")
  expect_eq(puzzles[2].size, 5, "second puzzle size")
end)

add_test("parse ignores empty lines", function()
  expect_eq(parse_puzzle("\n\n" .. sample_text .. "\n\n").size, 5, "size")
end)

add_test("valid puzzle has no error", function()
  expect_eq(validate_puzzle(parse_puzzle(sample_text)), nil, "no error")
end)

-- each case breaks the sample in one way; validate_puzzle must report exactly this error code
add_test("invalid puzzles are reported", function()
  local cases = {
    {
      label = "blk too long",
      text = "a....\na..d.\n.$$d.\nbbbbb\n.....",
      expected = "E_BLOCK_LEN",
    },
    {
      label = "blk of len 1",
      text = "a....\na..d.\n.$$d.\nbbb.e\n.c..e",
      expected = "E_BLOCK_LEN",
    },
    {
      label = "missing spec",
      text = "a....\na..d.\n...d.\nbbb.e\n....e",
      expected = "E_NO_SPECIAL",
    },
    {
      label = "row too short",
      text = "a....\na..d\n.$$d.\nbbb.e\n....e",
      expected = "E_SQUARE",
    },
    {
      label = "too few rows",
      text = "a....\na..d.\n.$$d.\nbbb.e",
      expected = "E_SQUARE",
    },
    {
      label = "brd too small",
      text = "a...\na.d.\n$$d.\nbb..",
      expected = "E_SIZE",
    },
    {
      label = "unknown character",
      text = "a....\na..d.\n.$$d.\nbbb.e\n#...e",
      expected = "E_CHARS",
    },
    {
      label = "uppercase letter",
      text = "a....\na..d.\n.$$d.\nbbb.e\nCC..e",
      expected = "E_CHARS",
    },
  }
  for case in all(cases) do
    expect_eq(validate_puzzle(parse_puzzle("2 vega\n" .. case.text)), case.expected, case.label)
  end
end)

add_test("parse reads min_moves and name, validation needs them", function()
  local puzzle = parse_puzzle(sample_text)
  expect_eq(puzzle.min_moves, 2, "min_moves")
  expect_eq(puzzle.name, "vega", "name")
  expect_eq(puzzle.size, 5, "header line is no grid row")
  expect_eq(validate_puzzle(parse_puzzle(grid_text)), "E_MIN_MOVES", "no header line")
  expect_eq(validate_puzzle(parse_puzzle("0 vega\n" .. grid_text)), "E_MIN_MOVES", "min_moves 0")
  local cases = {
    {"2\n", "no name"},
    {"2 aldebaran\n", "9 chars"},
    {"2 vega2\n", "digit"},
    {"2 Vega\n", "uppercase"},
  }
  for case in all(cases) do
    expect_eq(validate_puzzle(parse_puzzle(case[1] .. grid_text)), "E_NAME", case[2])
  end
  expect_eq(validate_puzzle(parse_puzzle("2 achernar\n" .. grid_text)), nil, "8 chars")
end)

add_test("find_puzzle_error finds a name used twice", function()
  local vega, mira = parse_puzzle(sample_text), parse_puzzle("2 mira\n" .. grid_text)
  expect_eq(find_puzzle_error({vega, mira}), nil, "names differ")
  local i, error_code = find_puzzle_error({vega, mira, vega})
  expect_eq(i, 3, "3rd puzzle")
  expect_eq(error_code, "E_NAME_DUP", "error code")
end)
