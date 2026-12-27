-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- puzzles_list.lua

-- pzl_is: pzl idxs in tile order. fst_row: top row shown
function mk_list(pzls)
  local pzl_is = {}
  for i = 1, #pzls do
    local j = #pzl_is
    while j >= 1 and is_after(pzls[pzl_is[j]], pzls[i]) do
      pzl_is[j + 1] = pzl_is[j]
      j -= 1
    end
    pzl_is[j + 1] = i
  end
  return {pzl_is = pzl_is, sel_i = 1, fst_row = 1}
end

-- by min_mvs, then name
function is_after(p, q)
  if p.min_mvs != q.min_mvs then
    return p.min_mvs > q.min_mvs
  else
    return p.name > q.name
  end
end

-- d: +-1 or +-n_cols. no tile there: stays
function mv_list_sel(list, d)
  local i = list.sel_i + d
  if i >= 1 and i <= #list.pzl_is then
    list.sel_i = i
  end
  -- keeps the sel row on screen
  local n_cols, n_rows = list_lyt.n_cols, list_lyt.n_rows
  local sel_row = flr((list.sel_i - 1) / n_cols) + 1
  list.fst_row =
    mid(sel_row - n_rows + 1, list.fst_row, sel_row)
end

-- fst unsolved pzl. all solved: sel stays
function sel_unsolved(list)
  local i, n_pzls = 1, #list.pzl_is
  while i <= n_pzls and load_best(list.pzl_is[i]) > 0 do
    i += 1
  end
  mv_list_sel(list, i - list.sel_i)
end

-- next page, after the lst the fst. sel keeps its place
function page_list(list)
  local n_cols, n_rows = list_lyt.n_cols, list_lyt.n_rows
  local n_pzls = #list.pzl_is
  local page = (list.fst_row - 1) \ n_rows + 1
  local fst_row = page * n_rows + 1
  if page * n_rows * n_cols >= n_pzls then fst_row = 1 end
  local d = (fst_row - list.fst_row) * n_cols
  list.sel_i = min(list.sel_i + d, n_pzls)
  list.fst_row = fst_row
end
