-- main.lua

gm = {}

function _init()
  gm.pzls = parse_pzls(pzl_txts)
  init_save(#gm.pzls)
  gm.list = mk_list(gm.pzls)
  show_list()
end

function _update()
  if gm.st == "list" then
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
end

function show_list()
  gm.st = "list"
  -- no label: removes the item
  menuitem(1)
  menuitem(2)
end

function start_pzl(pzl_i)
  gm.pzl_i = pzl_i
  gm.brd = mk_brd(gm.pzls[pzl_i])
  gm.is_solved = false
  init_lyt(gm.brd)
  gm.st = "play"
  menuitem(1, "restart puzzle", restart_pzl)
  menuitem(2, "puzzle list", show_list)
end

-- the saved best stays
function restart_pzl()
  start_pzl(gm.pzl_i)
end

function update_list()
  local list = gm.list
  local n_cols = list_lyt.n_cols
  if btnp(⬆️) then mv_list_sel(list, -n_cols) end
  if btnp(⬇️) then mv_list_sel(list, n_cols) end
  if btnp(⬅️) then mv_list_sel(list, -1) end
  if btnp(➡️) then mv_list_sel(list, 1) end
  if btnp(❎) or btnp(🅾️) then
    start_pzl(list.pzl_is[list.sel_i])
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
  if btnp(❎) then select_next(gm.brd, "H") end
  if btnp(🅾️) then select_next(gm.brd, "V") end
end

function handle_mv()
  local blk = gm.brd.sel_blk
  if blk != nil then
    local d = 0
    if btnp(⬅️) and blk.orient == "H" then d = -1 end
    if btnp(➡️) and blk.orient == "H" then d = 1 end
    if btnp(⬆️) and blk.orient == "V" then d = -1 end
    if btnp(⬇️) and blk.orient == "V" then d = 1 end
    if d != 0 and can_mv(gm.brd, blk, d) then
      mv_blk(gm.brd, blk, d)
      blk.ofs = -2 * d
      if is_solved(gm.brd) then
        gm.is_solved = true
        save_best(gm.pzl_i, gm.brd.n_mvs)
      end
    end
  end
end
