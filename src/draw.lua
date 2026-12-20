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

cell_size = 16  -- pixels per cell: 6x6 = 96 px, 7x7 = 112 px of the 128 px screen

-- pixel positions of the current puzzle's brd, set by init_lyt when a puzzle starts
lyt = {}

function init_lyt(brd)
  lyt.brd_fst = flr((128 - brd.size * cell_size) / 2)  -- centred, x = y
  lyt.brd_lst = lyt.brd_fst + brd.size * cell_size - 1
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
  return lyt.brd_fst + (col - 1) * cell_size, lyt.brd_fst + (row - 1) * cell_size
end

function draw_brd(brd)
  local fst, lst = lyt.brd_fst, lyt.brd_lst
  rectfill(fst, fst, lst, lst, clrs.brd)
  rect(fst - 1, fst - 1, lst + 1, lst + 1, clrs.frm)
  draw_exit()
  -- clipped to the brd, so the spec blk vanishes through the exit
  clip(fst, fst, lst - fst + 1, lst - fst + 1)
  for blk in all(brd.blx) do
    draw_blk(brd, blk)
  end
  clip()
end

-- centred above the brd; a char is 4 px wide
function draw_msg(msg)
  print(msg, 64 - #msg * 2, 2, clrs.msg)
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
  local width, height = cell_size, cell_size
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
