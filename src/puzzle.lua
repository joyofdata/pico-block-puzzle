-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- puzzle.lua

function parse_pzls(txts)
  local pzls = {}
  for txt in all(txts) do
    add(pzls, parse_pzl(txt))
  end
  check_pzls(pzls)
  return pzls
end

-- 1st line: "<min_mvs> <name>", then the grid rows
function parse_pzl(txt)
  local grid_rows = {}
  for txt_line in all(split(txt, "\n", false)) do
    if txt_line != "" then
      add(grid_rows, txt_line)
    end
  end
  local hdr = split(deli(grid_rows, 1), " ", false)
  return {
    min_mvs = tonum(hdr[1]),
    name = hdr[2],
    sz = #grid_rows,
    grid_rows = grid_rows,
    blx = read_blx(grid_rows),
  }
end

-- one blk per char, in reading order
function read_blx(grid_rows)
  local chars = {}
  local cls_by_char = {}
  for row = 1, #grid_rows do
    local grid_row = grid_rows[row]
    for col = 1, #grid_row do
      local char = grid_row[col]
      if char != "." then
        if cls_by_char[char] == nil then
          cls_by_char[char] = {}
          add(chars, char)
        end
        add(cls_by_char[char], {col = col, row = row})
      end
    end
  end
  local blx = {}
  for char in all(chars) do
    add(blx, mk_blk(char, cls_by_char[char]))
  end
  return blx
end

-- cs in reading order: cs[1] is the top-left cl
function mk_blk(char, cs)
  local fst = cs[1]
  return {
    blk = char,
    col = fst.col,
    row = fst.row,
    len = #cs,
    orient = cs[#cs].row == fst.row and "H" or "V",
  }
end

-- the fst err code, or nil
function validate_pzl(pzl)
  if pzl.min_mvs == nil or pzl.min_mvs < 1 then
    return "E_MIN_MOVES"
  end
  if not is_name(pzl.name) then
    return "E_NAME"
  end
  local sz = pzl.sz
  for grid_row in all(pzl.grid_rows) do
    if #grid_row != sz then
      return "E_SQUARE"
    end
  end
  if sz < 5 or sz > 7 then
    return "E_SIZE"
  end
  local has_spec_blk = false
  for blk in all(pzl.blx) do
    local code = ord(blk.blk)
    if blk.blk != "$"
      and (code < ord("a") or code > ord("z")) then
      return "E_CHARS"
    end
    if blk.len < 2 or blk.len > sz - 1 then
      return "E_BLOCK_LEN"
    end
    has_spec_blk = has_spec_blk or blk.blk == "$"
  end
  if not has_spec_blk then
    return "E_NO_SPECIAL"
  end
  return nil
end

-- 1..8 letters a-z
function is_name(name)
  if name == nil or #name < 1 or #name > 8 then
    return false
  else
    local is_ok = true
    for i = 1, #name do
      is_ok = is_ok and name[i] >= "a" and name[i] <= "z"
    end
    return is_ok
  end
end

-- idx and err code of the fst invalid pzl, or nil
function find_pzl_err(pzls)
  local is_used = {}
  for i = 1, #pzls do
    local pzl = pzls[i]
    local err = validate_pzl(pzl)
    if err == nil and is_used[pzl.name] then
      err = "E_NAME_DUP"
    end
    if err != nil then
      return i, err
    else
      is_used[pzl.name] = true
    end
  end
  return nil
end

function check_pzls(pzls)
  local i, err = find_pzl_err(pzls)
  assert(i == nil,
    "puzzle " .. tostr(i) .. ": " .. tostr(err))
end
