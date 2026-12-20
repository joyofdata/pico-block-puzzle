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
}

-- brd: 104 px inside the frm for every size, centred (x = y); frm at 11 and 116
lyt = {brd_fst = 12, brd_lst = 115}

font_height = 5  -- px, default font
text_gap = 3     -- px between a text and the frm

-- text above and below the frm
lyt.top_y = lyt.brd_fst - 1 - text_gap - font_height
lyt.bottom_y = lyt.brd_lst + 1 + text_gap + 1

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
function draw_moves(n_moves, best)
  local best_text = tostr(best)
  if best == 0 then
    best_text = "-"
  elseif best == 255 then
    best_text = "255+"
  end
  draw_msg("moves: " .. n_moves .. "  best: " .. best_text, lyt.bottom_y)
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
