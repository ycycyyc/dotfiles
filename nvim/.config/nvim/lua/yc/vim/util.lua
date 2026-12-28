---@class YcVim.util
local util = {}

---@param key string
---@param mode string
util.feedkey = function(key, mode)
  -- 这里的true和false是什么意思?
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(key, true, false, true), mode, true)
end

util.buf_only = function()
  local api = vim.api
  local cur = api.nvim_get_current_buf()

  local list = api.nvim_list_bufs()

  for _, i in ipairs(list) do
    if vim.fn.buflisted(i) == 1 then
      if i ~= cur then
        api.nvim_buf_delete(i, { force = false })
      end
    end
  end
end

function util.i_move_to_end()
  util.feedkey("<esc>", "n")
  util.feedkey("A", "n")
end

---@return integer[]
function util.get_visual_selection()
  ---@type integer | integer[]
  local startp = vim.fn.getpos "v" -- len == 4
  startp = startp[2]

  ---@type integer | integer[]
  local endp = vim.fn.getpos "." -- len == 4
  endp = endp[2]

  return { startp, endp }
end

---@param match function
---@return integer[]
local get_winnums = function(match)
  local win_nums = {}
  local wins = vim.api.nvim_list_wins()
  for _, win_num in ipairs(wins) do
    local buf_num = vim.fn.winbufnr(win_num)
    local ft = vim.api.nvim_get_option_value("filetype", { buf = buf_num })
    if match(ft) then
      table.insert(win_nums, win_num)
    end
  end
  return win_nums
end

---@param wanted string
---@return integer[]
function util.get_winnums_byft(wanted)
  return get_winnums(function(ft)
    return ft == wanted
  end)
end

---@param wanted string
---@return integer[]
function util.get_winnums_like_ft(wanted)
  return get_winnums(function(ft)
    return string.match(ft, wanted) ~= nil
  end)
end

---@param theme string
---@return string
util.theme = function(theme)
  return string.format("%%#%s#", theme)
end

---@param a string
---@param content string
---@param b string|nil
---@return string
util.add_theme = function(a, content, b)
  if b ~= nil then
    return string.format("%s %s %s", util.theme(a), content, util.theme(b))
  else
    return string.format("%s %s", util.theme(a), content)
  end
end

---@param c string
---@return number
util.evaluates_width = function(c)
  local evaluates_width_func = vim.api.nvim_eval_statusline
  local res = evaluates_width_func(c, { use_tabline = true })
  return res.width
end

local mouseEnable = false ---@type boolean

---@param enable boolean?
util.toggle_mouse = function(enable)
  local on = function()
    vim.opt.mouse = "nv"
    mouseEnable = true
    vim.notify("set mouse=nv", vim.log.levels.INFO, {
      id = "toggle_mouse",
      title = "mouse mode",
    })
  end

  local off = function()
    vim.opt.mouse = ""
    mouseEnable = false
    vim.notify("set mouse=", vim.log.levels.INFO, {
      id = "toggle_mouse",
      title = "mouse mode",
    })
  end

  if enable == true then
    on()
  elseif enable == false then
    off()
  elseif mouseEnable == false then
    on()
  else
    off()
  end
end

---@return boolean
util.has_sqlite = function()
  local ok, ffi = pcall(require, "ffi")
  if not ok then
    return false
  end
  local loaded = pcall(ffi.load, "sqlite3")
  return loaded
end

return util
