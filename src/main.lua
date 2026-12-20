-- main.lua

game = {}

function _init()
  game.puzzles = parse_puzzles(puzzle_texts)
  init_save(#game.puzzles)
  game.puzzle_i = flr(rnd(#game.puzzles)) + 1
  game.brd = make_brd(game.puzzles[game.puzzle_i])
  game.is_solved = false
  init_lyt(game.brd)
end

function _update()
  if not game.is_solved then
    handle_sel()
    handle_move()
  end
end

function _draw()
  cls(clrs.bgr)
  draw_brd(game.brd)
  if game.is_solved then
    draw_msg("solved!", lyt.top_y)
  end
  draw_moves(game.brd.n_moves, get_best(game.puzzle_i))
end

function handle_sel()
  if btnp(❎) then select_next(game.brd, "H") end
  if btnp(🅾️) then select_next(game.brd, "V") end
end

function handle_move()
  local blk = game.brd.sel_blk
  if blk != nil then
    local d = 0
    if btnp(⬅️) and blk.orient == "H" then d = -1 end
    if btnp(➡️) and blk.orient == "H" then d = 1 end
    if btnp(⬆️) and blk.orient == "V" then d = -1 end
    if btnp(⬇️) and blk.orient == "V" then d = 1 end
    if d != 0 and can_move(game.brd, blk, d) then
      move_blk(game.brd, blk, d)
      if is_solved(game.brd) then
        game.is_solved = true
        save_best(game.puzzle_i, game.brd.n_moves)
      end
    end
  end
end
