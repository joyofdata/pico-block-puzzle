-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- main.lua

gm = {}
-- sfx slots
snds = {step = 0, blkd = 1, sel = 2, list = 3, page = 4}
win_mus = 0 -- music pattern
ver = "1.2.2" -- set by /release

function _init()
  gm.pzls = parse_pzls(pzl_txts)
  init_save(#gm.pzls)
  gm.list = mk_list(gm.pzls)
  sel_unsolved(gm.list)
  show_list()
  show_info()
end

function _update()
  if gm.shows_info then
    if btnp(❎) or btnp(🅾️) then gm.shows_info = false end
  elseif gm.st == "list" then
    update_list()
  else
    update_play()
  end
end

function _draw()
  cls(clrs.bgr)
  if gm.st == "list" then
    draw_list(gm.list, gm.pzls)
  else
    draw_play()
  end
  if gm.shows_info then draw_info() end
end

function show_list()
  gm.st = "list"
  gm.shows_info = false
  menuitem(1, "info", show_info)
  -- no label: removes the item
  menuitem(2)
  menuitem(3)
end

function start_pzl(pzl_i)
  gm.pzl_i = pzl_i
  gm.brd = mk_brd(gm.pzls[pzl_i])
  gm.is_solved = false
  gm.held = btn()
  init_lyt(gm.brd)
  gm.st = "play"
  gm.shows_info = false
  menuitem(1, "restart puzzle", restart_pzl)
  menuitem(2, "puzzle list", show_list)
  menuitem(3, "info", show_info)
end

function show_info()
  gm.shows_info = true
end

-- the saved best stays
function restart_pzl()
  start_pzl(gm.pzl_i)
end

function update_list()
  local list = gm.list
  local n_cols = list_lyt.n_cols
  local sel_i = list.sel_i
  if btnp(⬆️) then mv_list_sel(list, -n_cols) end
  if btnp(⬇️) then mv_list_sel(list, n_cols) end
  if btnp(⬅️) then mv_list_sel(list, -1) end
  if btnp(➡️) then mv_list_sel(list, 1) end
  if list.sel_i != sel_i then sfx(snds.list) end
  if btnp(❎) then
    start_pzl(list.pzl_is[list.sel_i])
  elseif btnp(🅾️) then
    page_list(list)
    sfx(snds.page)
  end
end

function update_play()
  -- a step's ofs shrinks by 1 per frame
  for blk in all(gm.brd.blx) do
    if (blk.ofs or 0) != 0 then blk.ofs -= sgn(blk.ofs) end
  end
  if gm.is_solved then
    if btnp(❎) or btnp(🅾️) then
      show_list()
    end
  else
    handle_sel()
    handle_mv()
  end
  gm.held = btn()
end

function draw_play()
  local pzl = gm.pzls[gm.pzl_i]
  draw_brd(gm.brd)
  draw_msg("puzzle " .. pzl.name, lyt.top_y)
  if gm.is_solved then
    draw_trophy()
  end
  draw_mvs(gm.brd.n_mvs, load_best(gm.pzl_i), pzl.min_mvs)
end

function handle_sel()
  local brd = gm.brd
  local blk = brd.sel_blk
  if btnp(❎) then select_next(brd, "H") end
  if btnp(🅾️) then select_next(brd, "V") end
  if brd.sel_blk != blk then sfx(snds.sel) end
end

function handle_mv()
  local blk = gm.brd.sel_blk
  if blk != nil then
    local d, b = 0
    if btnp(⬅️) and blk.orient == "H" then d, b = -1, ⬅️ end
    if btnp(➡️) and blk.orient == "H" then d, b = 1, ➡️ end
    if btnp(⬆️) and blk.orient == "V" then d, b = -1, ⬆️ end
    if btnp(⬇️) and blk.orient == "V" then d, b = 1, ⬇️ end
    if d == 0 then
      -- no arrow along the block's axis
    elseif can_mv(gm.brd, blk, d) then
      mv_blk(gm.brd, blk, d)
      blk.ofs = -2 * d
      if is_solved(gm.brd) then
        gm.is_solved = true
        save_best(gm.pzl_i, gm.brd.n_mvs)
        music(win_mus)
      else
        sfx(snds.step)
      end
    elseif (gm.held & (1 << b)) == 0 then
      -- fresh press only, not repeat
      sfx(snds.blkd)
    end
  end
end
