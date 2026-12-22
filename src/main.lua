-- main.lua

game = {}

function _init()
  game.puzzles = parse_puzzles(puzzle_texts)
  init_save(#game.puzzles)
  game.list = make_list(game.puzzles)
  show_list()
end

function _update()
  if game.state == "list" then
    update_list()
  else
    update_play()
  end
end

function _draw()
  cls(clrs.bgr)
  if game.state == "list" then
    draw_list(game.list, game.puzzles)
  else
    draw_play()
  end
end

function show_list()
  game.state = "list"
  -- no label: removes the pause items
  menuitem(1)
  menuitem(2)
end

function start_puzzle(puzzle_i)
  game.puzzle_i = puzzle_i
  game.brd = make_brd(game.puzzles[puzzle_i])
  game.is_solved = false
  init_lyt(game.brd)
  game.state = "play"
  menuitem(1, "restart puzzle", restart_puzzle)
  menuitem(2, "puzzle list", show_list)
end

-- fresh brd: moves 0, nothing selected, unsolved; the saved best stays
function restart_puzzle()
  start_puzzle(game.puzzle_i)
end

function update_list()
  local list = game.list
  local n_cols = puzzles_list_layout.n_cols
  if btnp(⬆️) then move_list_sel(list, -n_cols) end
  if btnp(⬇️) then move_list_sel(list, n_cols) end
  if btnp(⬅️) then move_list_sel(list, -1) end
  if btnp(➡️) then move_list_sel(list, 1) end
  if btnp(❎) or btnp(🅾️) then
    start_puzzle(list.puzzle_is[list.sel_i])
  end
end

function update_play()
  if game.is_solved then
    if btnp(❎) or btnp(🅾️) then
      show_list()
    end
  else
    handle_sel()
    handle_move()
  end
end

function draw_play()
  draw_brd(game.brd)
  draw_msg("puzzle " .. game.puzzles[game.puzzle_i].name, lyt.top_y)
  if game.is_solved then
    draw_big_msg("solved!")
  end
  draw_moves(game.brd.n_moves, get_best(game.puzzle_i), game.puzzles[game.puzzle_i].min_moves)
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
