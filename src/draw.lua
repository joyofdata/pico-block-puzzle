-- draw.lua

clrs = {
  bgr = 1,  -- dark_blue
  brd = 0,  -- black
  frm = 6,  -- light_gray
  exit = 0, -- black
  -- other blx, by letter: a = 1st, b = 2nd, ... (repeats after the lst)
  blx = {
    12, -- blue
    9,  -- orange
    11, -- green
    10, -- yellow
    14, -- pink
    13, -- lavender
    15, -- peach
    4,  -- brown
    3,  -- dark_green
    2,  -- dark_purple
    1,  -- dark_blue
  },
  spec = 8, -- red
  sel = 7,  -- white
  msg = 7,  -- white
  min = 10, -- yellow: min below the brd
  tile_txt = 0, -- black
  tile_new = 6, -- light_gray: unsolved
  tile_best = 11, -- green: best = min
  tile_more = 10, -- yellow: best > min
  tile_sel = 7, -- white: frame of the sel tile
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

-- grid of tiles in reading order. a tile is its text (5 chars) with 2 px padding; the sel tile's frame lies 1 px
-- outside it, in the gap. the fst row's frame starts text_gap below the top line, the lst row's frame ends text_gap
-- above the screen's bottom.
puzzles_list_layout = {
  n_cols = 5,
  tile_w = 23,
  tile_h = font_height + 4,
  gap = 2,
  x0 = 3,
  fst_y = lyt.top_y + font_height + text_gap + 1,
}
puzzles_list_layout.row_h = puzzles_list_layout.tile_h + puzzles_list_layout.gap
puzzles_list_layout.n_rows =
  (127 - text_gap - puzzles_list_layout.fst_y - puzzles_list_layout.tile_h) \ puzzles_list_layout.row_h + 1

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

-- best: 0 (unsolved) -> "-", 99 or more -> "99"
function best_text(best)
  return best == 0 and "-" or tostr(min(best, 99))
end

-- leading spaces up to n chars
function pad(txt, n)
  while #txt < n do
    txt = " " .. txt
  end
  return txt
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

-- moves 3 chars, best 2 chars ("--" if unsolved)
function moves_text(n_moves, best)
  local best_txt = best == 0 and "--" or pad(best_text(best), 2)
  return "mvs:" .. pad(tostr(n_moves), 3) .. "  bst:" .. best_txt .. "  "
end

function min_text(min_moves)
  return "min:" .. pad(tostr(min_moves), 2)
end

-- centred; the min in its own colour
function draw_moves(n_moves, best, min_moves)
  local txt, min_txt = moves_text(n_moves, best), min_text(min_moves)
  local x = print(txt, 64 - (#txt + #min_txt) * 2, lyt.bottom_y, clrs.msg)
  print(min_txt, x, lyt.bottom_y, clrs.min)
end

-- best/min, 2 chars each
function tile_text(best, min_moves)
  return pad(best_text(best), 2) .. "/" .. pad(tostr(min_moves), 2)
end

function tile_clr(best, min_moves)
  if best == 0 then
    return clrs.tile_new
  elseif best <= min_moves then
    return clrs.tile_best
  else
    return clrs.tile_more
  end
end

-- top line: the sel puzzle; below: the visible rows of tiles
function draw_list(list, puzzles)
  local pl = puzzles_list_layout
  local sel_puzzle_i = list.puzzle_is[list.sel_i]
  local size = puzzles[sel_puzzle_i].size
  draw_msg("puzzle " .. sel_puzzle_i .. "  " .. size .. "x" .. size, lyt.top_y)
  for row = 1, pl.n_rows do
    for col = 1, pl.n_cols do
      local i = (list.fst_row + row - 2) * pl.n_cols + col
      local puzzle_i = list.puzzle_is[i]
      if puzzle_i != nil then
        local x = pl.x0 + (col - 1) * (pl.tile_w + pl.gap)
        local y = pl.fst_y + (row - 1) * pl.row_h
        local best, min_moves = get_best(puzzle_i), puzzles[puzzle_i].min_moves
        rectfill(x, y, x + pl.tile_w - 1, y + pl.tile_h - 1, tile_clr(best, min_moves))
        print(tile_text(best, min_moves), x + 2, y + 2, clrs.tile_txt)
        if i == list.sel_i then
          rect(x - 1, y - 1, x + pl.tile_w, y + pl.tile_h, clrs.tile_sel)
        end
      end
    end
  end
end

function draw_exit()
  local ex = lyt.exit
  line(ex.x1, ex.y1, ex.x2, ex.y2, clrs.exit)
end

function blk_color(blk)
  if blk.blk == "$" then
    return clrs.spec
  else
    return clrs.blx[(ord(blk.blk) - ord("a")) % #clrs.blx + 1]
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
