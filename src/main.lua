-- main.lua

game = {}

function _init()
  game.puzzles = parse_puzzles(puzzle_texts)
  game.brd = make_brd(rnd(game.puzzles))
  init_lyt(game.brd)
end

function _update()
  handle_sel()
  handle_movement()
end

function _draw()
  cls(clrs.bgr)
  draw_brd(game.brd)
end

function handle_sel()
  if btnp(❎) then select_next(game.brd, "H") end
  if btnp(🅾️) then select_next(game.brd, "V") end
end

function handle_movement()
  local blk = game.brd.sel_blk
  if blk == nil then
    return
  end
  local d = 0
  if btnp(⬅️) and blk.orient == "H" then d = -1 end
  if btnp(➡️) and blk.orient == "H" then d = 1 end
  if btnp(⬆️) and blk.orient == "V" then d = -1 end
  if btnp(⬇️) and blk.orient == "V" then d = 1 end
  if d != 0 and can_move(game.brd, blk, d) then
    move_blk(game.brd, blk, d)
  end
end
