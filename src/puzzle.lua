-- puzzle: turns the puzzle texts (src/puzzles.lua) into puzzle tables and checks them. pure logic, no drawing.
-- a puzzle is {min_moves, size, grid_rows, blx}: min_moves = fewest possible moves.
-- a blk is {blk, col, row, len, orient}: blk = its letter ($ = spec), orient = "H" or "V",
-- col/row = its top-left cell (1-based).

function parse_puzzles(texts)
  local puzzles = {}
  for text in all(texts) do
    add(puzzles, parse_puzzle(text))
  end
  check_puzzles(puzzles)
  return puzzles
end

-- empty lines are skipped, so line breaks after [[ and before ]] don't matter.
-- the fst line is min_moves, the others are the grid rows.
function parse_puzzle(text)
  local grid_rows = {}
  for text_line in all(split(text, "\n", false)) do
    if text_line != "" then
      add(grid_rows, text_line)
    end
  end
  local fst_line = deli(grid_rows, 1)
  return {min_moves = tonum(fst_line), size = #grid_rows, grid_rows = grid_rows, blx = read_blx(grid_rows)}
end

-- collects the cells of each character in reading order and turns each character into one blk
function read_blx(grid_rows)
  local chars = {}
  local cells_by_char = {}
  for row = 1, #grid_rows do
    local grid_row = grid_rows[row]
    for col = 1, #grid_row do
      local char = grid_row[col]
      if char != "." then
        if cells_by_char[char] == nil then
          cells_by_char[char] = {}
          add(chars, char)
        end
        add(cells_by_char[char], {col = col, row = row})
      end
    end
  end
  local blx = {}
  for char in all(chars) do
    add(blx, make_blk(char, cells_by_char[char]))
  end
  return blx
end

-- cells are in reading order, so the fst cell is the top-left one
function make_blk(char, cells)
  local fst = cells[1]
  return {
    blk = char,
    col = fst.col,
    row = fst.row,
    len = #cells,
    orient = cells[#cells].row == fst.row and "H" or "V",
  }
end

-- returns the fst error code (see README.md), or nil when the puzzle is valid
function validate_puzzle(puzzle)
  if puzzle.min_moves == nil or puzzle.min_moves < 1 then
    return "E_MIN_MOVES"
  end
  local size = puzzle.size
  for grid_row in all(puzzle.grid_rows) do
    if #grid_row != size then
      return "E_SQUARE"
    end
  end
  if size < 5 or size > 7 then
    return "E_SIZE"
  end
  local has_spec_blk = false
  for blk in all(puzzle.blx) do
    local code = ord(blk.blk)
    if blk.blk != "$" and (code < ord("a") or code > ord("z")) then
      return "E_CHARS"
    end
    if blk.len < 2 or blk.len > size - 1 then
      return "E_BLOCK_LEN"
    end
    has_spec_blk = has_spec_blk or blk.blk == "$"
  end
  if not has_spec_blk then
    return "E_NO_SPECIAL"
  end
  return nil
end

-- stops the cart with a message naming the fst invalid puzzle
function check_puzzles(puzzles)
  for i = 1, #puzzles do
    local error_code = validate_puzzle(puzzles[i])
    assert(error_code == nil, "puzzle " .. i .. ": " .. tostr(error_code))
  end
end
