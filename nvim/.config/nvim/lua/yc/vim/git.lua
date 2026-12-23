---@class YcVim.git
local git = {}

---@type { termguicolors: boolean, showtabline: integer }?
local saved_ui = nil

---@param shown boolean
local function set_winbar(shown)
  -- barbecue is absent when the winbar is disabled via YcVim.env.winbar
  local barbecue = package.loaded["barbecue.ui"]
  if barbecue then
    barbecue.toggle(shown)
  end
end

local function clear_all_winbar()
  local wins = vim.api.nvim_list_wins()
  for _, win_num in ipairs(wins) do
    vim.wo[win_num].winbar = ""
  end
end

--- Switches to the full-screen, true-color UI used by diff views. Idempotent.
git.enter_diff_ui = function()
  if saved_ui then
    return
  end

  saved_ui = {
    termguicolors = vim.o.termguicolors,
    showtabline = vim.o.showtabline,
  }
  vim.o.termguicolors = true
  vim.o.showtabline = 0
  set_winbar(false)

  -- (note): barbecue 的 update() 在 winbar 可见时，会把渲染放进 vim.schedule 里延后执行，执行时不会再检查 visible（barbecue/ui.lua:203）。
  -- diffview 执行 tab split 时会触发 BufWinEnter，winbar.lua 里的 updater 就在 toggle(false)
  -- 之前把一次渲染排进了队列，所以关闭后 winbar 又被画了出来。
  -- vim.schedule(clear_all_winbar) 排在它后面执行，
  vim.schedule(clear_all_winbar)
end

git.leave_diff_ui = function()
  if not saved_ui then
    return
  end

  vim.o.termguicolors = saved_ui.termguicolors
  vim.o.showtabline = saved_ui.showtabline
  set_winbar(true)
  saved_ui = nil
end

--- Opens a diff of the working tree, or of a single commit when `commit` is given.
--- Uses the Lua API rather than `:DiffviewOpen` so lazy.nvim's command stub can't re-split args.
---@param commit string?
git.diff_open = function(commit)
  local args = {} ---@type string[]
  if commit then
    if commit:find("^", 1, true) then
      vim.notify "it's first commit"
      args = { commit }
    else
      args = { commit .. "^!" }
    end
    vim.notify("Run cmd: DiffviewOpen " .. args[1])
  end

  require("diffview").open(args)
end

git.file_history = function()
  local file = vim.fn.expand "%:~:."
  require("diffview").file_history(nil, file ~= "" and { file } or {})
end

return git
