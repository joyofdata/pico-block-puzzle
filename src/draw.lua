-- draw.lua

clrs = {
  bgr = 1,  -- dark_blue
  brd = 0,  -- black
  frm = 6,  -- light_gray
  exit = 0, -- black
  h = 12,   -- blue
  v = 9,    -- orange
  spec = 8, -- red
  sel = 7,  -- white
  msg = 7,  -- white
  list_sel = 5, -- dark_gray
  min = 10, -- yellow
  big_msg = 10, -- yellow
  big_msg_bgr = 0, -- black
}

-- brd: 104 px inside the frm for every size, centred (x = y); frm at 11 and 116
lyt = {brd_fst = 12, brd_lst = 115}

font_height = 5  -- px, default font
text_gap = 3     -- px between a text and the frm

-- text above and below the frm
lyt.top_y = lyt.brd_fst - 1 - text_gap - font_height
lyt.bottom_y = lyt.brd_lst + 1 + text_gap + 1

-- xs: x of the columns id, size, best, min; clrs: their colours.
-- a row is its text plus the 1 px of the sel bar above it.
-- the fst row's bar starts text_gap below the header, the lst row's bar ends text_gap above the screen's bottom.
puzzles_list_layout = {
  xs = {16, 36, 68, 100},
  clrs = {clrs.msg, clrs.msg, clrs.msg, clrs.min},
  row_height = font_height + 1,
  fst_y = lyt.top_y + font_height + text_gap + 1,
}
puzzles_list_layout.n_rows =
  (127 - text_gap - font_height - puzzles_list_layout.fst_y) \ puzzles_list_layout.row_height + 1

-- cells of 20/17/14 px for 5x5/6x6/7x7, centred in the brd (2/1/3 px padding).
-- the - 2 leaves at least 1 px padding: blk to frm gap >= the 2 px blk gap.
function init_lyt(brd)
  local brd_px = lyt.brd_lst - lyt.brd_fst + 1
  local cell_size = (brd_px - 2) \ brd.size
  lyt.cell_size = cell_size
  lyt.cells_fst = lyt.brd_fst + (brd_px - brd.size * cell_size) \ 2
  local frm = lyt.brd_lst + 1
  local spec_blk = get_spec_blk(brd)
  assert(spec_blk, "no spec blk")
  local x, y = cell_to_screen(spec_blk.col, spec_blk.row)
  if spec_blk.orient == "H" then
    lyt.exit = {x1 = frm, y1 = y, x2 = frm, y2 = y + cell_size - 1}
  else
    lyt.exit = {x1 = x, y1 = frm, x2 = x + cell_size - 1, y2 = frm}
  end
end

function cell_to_screen(col, row)
  local fst, cell_size = lyt.cells_fst, lyt.cell_size
  return fst + (col - 1) * cell_size, fst + (row - 1) * cell_size
end

function draw_brd(brd)
  local fst, lst = lyt.brd_fst, lyt.brd_lst
  rectfill(fst, fst, lst, lst, clrs.brd)
  rect(fst - 1, fst - 1, lst + 1, lst + 1, clrs.frm)
  draw_exit()
  -- clipped to the cells: nothing outside them is drawn (spec blk leaving)
  local cells_px = brd.size * lyt.cell_size
  clip(lyt.cells_fst, lyt.cells_fst, cells_px, cells_px)
  for blk in all(brd.blx) do
    draw_blk(brd, blk)
  end
  clip()
end

-- centred; a char is 4 px wide
function draw_msg(msg, y)
  print(msg, 64 - #msg * 2, y, clrs.msg)
end

-- best: 0 = unsolved, 255 = 255 or more
function best_text(best)
  if best == 0 then
    return "-"
  elseif best == 255 then
    return "255+"
  else
    return tostr(best)
  end
end

-- double size (wide and tall), centred on the brd, on a box with 2 px padding
function draw_big_msg(msg)
  local txt = "\^w\^t" .. msg
  -- off-screen: measures only; - 2: the last char's spacing (1 px, wide)
  local width = print(txt, 0, -20) - 2
  local x, y = 64 - width \ 2, 64 - font_height
  rectfill(x - 2, y - 2, x + width + 1, y + 2 * font_height + 1, clrs.big_msg_bgr)
  print(txt, x, y, clrs.big_msg)
end

function draw_moves(n_moves, best)
  draw_msg("moves: " .. n_moves .. "  best: " .. best_text(best), lyt.bottom_y)
end

function draw_list(list, puzzles)
  draw_row({"id", "size", "best", "min"}, lyt.top_y)
  for row = 1, puzzles_list_layout.n_rows do
    local i = list.fst_i + row - 1
    local puzzle_i = list.puzzle_is[i]
    if puzzle_i != nil then
      local y = puzzles_list_layout.fst_y + (row - 1) * puzzles_list_layout.row_height
      if i == list.sel_i then
        rectfill(0, y - 1, 127, y + font_height, clrs.list_sel)
      end
      local puzzle = puzzles[puzzle_i]
      draw_row({puzzle_i, puzzle.size, best_text(get_best(puzzle_i)), puzzle.min_moves}, y)
    end
  end
end

function draw_row(texts, y)
  for k = 1, #texts do
    print(texts[k], puzzles_list_layout.xs[k], y, puzzles_list_layout.clrs[k])
  end
end

function draw_exit()
  local ex = lyt.exit
  line(ex.x1, ex.y1, ex.x2, ex.y2, clrs.exit)
end

function blk_color(blk)
  if blk.blk == "$" then
    return clrs.spec
  elseif blk.orient == "H" then
    return clrs.h
  else
    return clrs.v
  end
end

function draw_blk(brd, blk)
  local x, y = cell_to_screen(blk.col, blk.row)
  local width, height = lyt.cell_size, lyt.cell_size
  if blk.orient == "H" then
    width *= blk.len
  else
    height *= blk.len
  end
  -- 1 px inset on every side keeps neighbouring blx visibly apart
  rectfill(x + 1, y + 1, x + width - 2, y + height - 2, blk_color(blk))
  if blk == brd.sel_blk then
    rect(x, y, x + width - 1, y + height - 1, clrs.sel)
  end
end
