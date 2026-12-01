-- Elixir impl <-> test pairing:
--   lib/foo/bar.ex  <->  test/foo/bar_test.exs
-- Opening one auto-opens the other in a vertical split (impl left, test right),
-- once per buffer. <leader>tf opens/jumps to the counterpart manually.

local function alternate(path)
  if path:find("/deps/") or path:find("/_build/") then
    return nil
  end
  local root, rel = path:match("^(.*)/lib/(.+)%.ex$")
  if root then
    return root .. "/test/" .. rel .. "_test.exs", "rightbelow"
  end
  root, rel = path:match("^(.*)/test/(.+)_test%.exs$")
  if root then
    return root .. "/lib/" .. rel .. ".ex", "leftabove"
  end
end

local function find_win(file)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)) == file then
      return win
    end
  end
end

-- Show the counterpart of the current buffer. Returns false if there is none.
local function open_alternate(focus)
  local alt, side = alternate(vim.api.nvim_buf_get_name(0))
  if not alt or vim.fn.filereadable(alt) == 0 then
    return false
  end
  local win = find_win(alt)
  if not win then
    local cur = vim.api.nvim_get_current_win()
    vim.cmd(side .. " vsplit " .. vim.fn.fnameescape(alt))
    win = vim.api.nvim_get_current_win()
    vim.api.nvim_set_current_win(cur)
  end
  if focus then
    vim.api.nvim_set_current_win(win)
  end
  return true
end

vim.api.nvim_create_autocmd("BufWinEnter", {
  group = vim.api.nvim_create_augroup("elixir_alternate", { clear = true }),
  pattern = { "*/lib/*.ex", "*/test/*_test.exs" },
  callback = function(ev)
    if vim.b[ev.buf].elixir_alternate_done then
      return
    end
    vim.b[ev.buf].elixir_alternate_done = true
    vim.schedule(function()
      -- only for a normal file window that still shows this buffer (not pickers/previews/floats)
      local win = vim.api.nvim_get_current_win()
      if
        vim.api.nvim_win_get_buf(win) == ev.buf
        and vim.api.nvim_win_get_config(win).relative == ""
        and vim.bo[ev.buf].buftype == ""
      then
        open_alternate(false)
      end
    end)
  end,
})

vim.keymap.set("n", "<leader>tf", function()
  if not open_alternate(true) then
    vim.notify("No matching impl/test file", vim.log.levels.WARN)
  end
end, { desc = "Impl <-> Test File" })

return {}
