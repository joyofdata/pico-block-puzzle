-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- draw.lua

clrs = {
  bgr = 1,  -- dark_blue
  brd = 5,  -- dark_gray
  frm = 7,  -- white
  exit = 5, -- dark_gray
  -- other blx by letter: a = 1st, repeating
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
  min = 10, -- yellow
  tile_txt = 0, -- black
  tile_new = 6, -- light_gray: unsolved
  tile_best = 11, -- green: best = min
  tile_more = 10, -- yellow: best > min
  tile_sel = 7, -- white
  tags = {
    12, -- blue
    14, -- pink
  },
  info_bgr = 7, -- white
  info_frm = 0, -- black
  info_txt = 0, -- black
  ttl_skip = 10, -- yellow: hard to read on white
}

sprs = {trophy = 1} -- 32x32 px

-- brd: 104 px inside the frm (x = y)
lyt = {brd_fst = 12, brd_lst = 115}

font_ht = 5
txt_gap = 3 -- px between txt and frm

lyt.top_y = lyt.brd_fst - 1 - txt_gap - font_ht
lyt.bottom_y = lyt.brd_lst + 1 + txt_gap + 1

list_lyt = {
  n_cols = 5,
  tile_w = 23,
  tile_ht = font_ht + 4,
  tag_w = 3,
  gap = 2,
  x0 = 3,
  fst_y = lyt.top_y + font_ht + txt_gap + 1,
}
list_lyt.row_ht = list_lyt.tile_ht + list_lyt.gap
list_lyt.n_rows = (127 - txt_gap - list_lyt.fst_y
  - list_lyt.tile_ht) \ list_lyt.row_ht + 1

-- ttl: 2x size (wide + tall), 4 px gap below
info_lyt = {line_ht = font_ht + 2, gap = 9, ttl_gap = 4}
info_lyt.ttl_ht = font_ht * 2

-- - 2: >= 1 px padding around the cls
function init_lyt(brd)
  local brd_px = lyt.brd_lst - lyt.brd_fst + 1
  local cl_sz = (brd_px - 2) \ brd.sz
  lyt.cl_sz = cl_sz
  lyt.cls_fst = lyt.brd_fst + (brd_px - brd.sz * cl_sz) \ 2
  local frm = lyt.brd_lst + 1
  local spec = spec_blk(brd)
  assert(spec, "no spec blk")
  local x, y = cl_to_screen(spec.col, spec.row)
  if spec.orient == "H" then
    lyt.exit = {x1 = frm, y1 = y, x2 = frm, y2 = y + cl_sz - 1}
  else
    lyt.exit = {x1 = x, y1 = frm, x2 = x + cl_sz - 1, y2 = frm}
  end
end

function cl_to_screen(col, row)
  local fst, sz = lyt.cls_fst, lyt.cl_sz
  return fst + (col - 1) * sz, fst + (row - 1) * sz
end

function draw_brd(brd)
  local fst, lst = lyt.brd_fst, lyt.brd_lst
  rectfill(fst, fst, lst, lst, clrs.brd)
  rect(fst - 1, fst - 1, lst + 1, lst + 1, clrs.frm)
  draw_exit()
  -- nothing outside the cls (spec blk leaving)
  local cls_px = brd.sz * lyt.cl_sz
  clip(lyt.cls_fst, lyt.cls_fst, cls_px, cls_px)
  for blk in all(brd.blx) do
    draw_blk(brd, blk)
  end
  clip()
end

-- centred; a char is 4 px wide
function draw_msg(msg, y, clr)
  print(msg, 64 - #msg * 2, y, clr or clrs.msg)
end

-- 0 (unsolved): "-", max "99"
function best_txt(best)
  return best == 0 and "-" or tostr(min(best, 99))
end

-- leading spaces up to n chars
function pad(txt, n)
  while #txt < n do
    txt = " " .. txt
  end
  return txt
end

-- centred on the brd; pulsates (56..64 px,
-- every 1.6 s), glows 0.2 s every second
function draw_trophy()
  local n = sprs.trophy
  local sz = (30.5 + 2 * cos(t() / 1.6)) \ 1 * 2
  local x = (lyt.brd_fst + lyt.brd_lst + 1 - sz) \ 2
  if t() % 1 < 0.2 then
    pal(9, 10)
    pal(10, 7)
  end
  sspr(n % 16 * 8, n \ 16 * 8, 32, 32, x, x, sz, sz)
  pal()
end

function mvs_txt(n_mvs, best)
  local bst = best == 0 and "--" or pad(best_txt(best), 2)
  return "mvs:" .. pad(tostr(n_mvs), 3)
    .. "  bst:" .. bst .. "  "
end

function min_txt(min_mvs)
  return "min:" .. pad(tostr(min_mvs), 2)
end

-- centred; min in its own clr
function draw_mvs(n_mvs, best, min_mvs)
  local txt, m = mvs_txt(n_mvs, best), min_txt(min_mvs)
  local y = lyt.bottom_y
  local x = print(txt, 64 - (#txt + #m) * 2, y, clrs.msg)
  print(m, x, y, clrs.min)
end

function tile_txt(best, min_mvs)
  return pad(best_txt(best), 2) .. "/" .. pad(tostr(min_mvs), 2)
end

function tile_clr(best, min_mvs)
  if best == 0 then
    return clrs.tile_new
  elseif best <= min_mvs then
    return clrs.tile_best
  else
    return clrs.tile_more
  end
end

-- top line: the sel pzl; below: the visible tile rows
function draw_list(list, pzls)
  local ll = list_lyt
  local sel_pzl = pzls[list.pzl_is[list.sel_i]]
  local sz = sel_pzl.sz
  draw_msg(sel_pzl.name .. "  " .. sz .. "x" .. sz, lyt.top_y)
  for row = 1, ll.n_rows do
    for col = 1, ll.n_cols do
      local i = (list.fst_row + row - 2) * ll.n_cols + col
      local pzl_i = list.pzl_is[i]
      if pzl_i != nil then
        local x = ll.x0 + (col - 1) * (ll.tile_w + ll.gap)
        local y = ll.fst_y + (row - 1) * ll.row_ht
        local best, min_mvs =
          load_best(pzl_i), pzls[pzl_i].min_mvs
        rectfill(x, y, x + ll.tile_w - 1, y + ll.tile_ht - 1,
          tile_clr(best, min_mvs))
        draw_tag(load_tag(pzl_i), x, y)
        print(tile_txt(best, min_mvs), x + 2, y + 2,
          clrs.tile_txt)
        if i == list.sel_i then
          rect(x - 1, y - 1, x + ll.tile_w, y + ll.tile_ht,
            clrs.tile_sel)
        end
      end
    end
  end
end

-- along the tile's left edge
function draw_tag(tag, x, y)
  local ll = list_lyt
  if tag != 0 then
    rectfill(x, y, x + ll.tag_w - 1, y + ll.tile_ht - 1,
      clrs.tags[tag])
  end
end

-- "block puzzle", 2x size, a blk clr per letter
-- (ttl_skip left out, repeating)
function ttl_txt()
  local ttl, s, n = "block puzzle", "\^w\^t", 0
  for i = 1, #ttl do
    local c = sub(ttl, i, i)
    if c != " " then
      repeat
        n = n % #clrs.blx + 1
      until clrs.blx[n] != clrs.ttl_skip
      local clr = clrs.blx[n]
      s ..= "\f" .. sub("0123456789abcdef", clr + 1, clr + 1)
    end
    s ..= c
  end
  return s, #ttl * 8
end

-- box centred on the screen, gap: px between txt and frm
function draw_info()
  local il = info_lyt
  local ttl, ttl_w = ttl_txt()
  local w = ttl_w
  local txts = {"by raffael", ver, "",
    "github.com/joyofdata/", "pico-block-puzzle"}
  for txt in all(txts) do
    w = max(w, #txt * 4)
  end
  local ttl_bot = il.ttl_ht + il.ttl_gap
  local ht = ttl_bot + #txts * il.line_ht
    - (il.line_ht - font_ht)
  local x, y, g = 64 - w \ 2, 64 - ht \ 2, il.gap
  local x1, y1 = x - g - 1, y - g - 1
  local x2, y2 = x + w - 1 + g, y + ht + g
  rectfill(x1, y1, x2, y2, clrs.info_bgr)
  rect(x1, y1, x2, y2, clrs.info_frm)
  print(ttl, 64 - ttl_w \ 2, y)
  for i, txt in ipairs(txts) do
    draw_msg(txt, y + ttl_bot + (i - 1) * il.line_ht,
      clrs.info_txt)
  end
end

function draw_exit()
  local ex = lyt.exit
  line(ex.x1, ex.y1, ex.x2, ex.y2, clrs.exit)
end

function blk_clr(blk)
  if blk.blk == "$" then
    return clrs.spec
  else
    return clrs.blx[(ord(blk.blk) - ord("a")) % #clrs.blx + 1]
  end
end

function draw_blk(brd, blk)
  local x, y = cl_to_screen(blk.col, blk.row)
  -- after a step: ofs quarter cls back
  local o = (blk.ofs or 0) * (lyt.cl_sz \ 4)
  local w, ht = lyt.cl_sz, lyt.cl_sz
  if blk.orient == "H" then
    w *= blk.len
    x += o
  else
    ht *= blk.len
    y += o
  end
  -- 1 px inset: neighbouring blx stay apart
  rectfill(x + 1, y + 1, x + w - 2, y + ht - 2, blk_clr(blk))
  if blk == brd.sel_blk then
    rect(x, y, x + w - 1, y + ht - 1, clrs.sel)
  end
end
