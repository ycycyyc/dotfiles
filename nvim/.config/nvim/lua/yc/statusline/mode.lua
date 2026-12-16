-- [label, highlight suffix]; looked up by full mode, then its first two chars, then its first char
-- stylua: ignore
local MODES = {
  n        = { "NORMAL",    "Normal" },
  no       = { "O-PENDING", "Normal" },
  v        = { "VISUAL",    "Visual" },
  V        = { "V-LINE",    "Visual" },
  ["\22"]  = { "V-BLOCK",   "Visual" },
  s        = { "SELECT",    "Select" },
  S        = { "S-LINE",    "Select" },
  ["\19"]  = { "S-BLOCK",   "Select" },
  i        = { "INSERT",    "Insert" },
  R        = { "REPLACE",   "Insert" },
  Rv       = { "V-REPLACE", "Insert" },
  r        = { "REPLACE",   "Insert" },
  rm       = { "MORE",      "Normal" },
  ["r?"]   = { "CONFIRM",   "Terminal" },
  c        = { "COMMAND",   "Command" },
  cv       = { "EX",        "Command" },
  ce       = { "EX",        "Command" },
  ["!"]    = { "SHELL",     "Terminal" },
  t        = { "TERMINAL",  "Terminal" },
}

local cache = {} ---@type table<string, string>

---@type yc.statusline.Section
return {
  name = "mode",
  events = { { "ModeChanged" } },
  update = function()
    local mode = vim.api.nvim_get_mode().mode
    if not cache[mode] then
      local entry = MODES[mode] or MODES[mode:sub(1, 2)] or MODES[mode:sub(1, 1)] or MODES.n
      cache[mode] = YcVim.util.add_theme("StatusLineMode" .. entry[2], entry[1], "StatusLineNormal")
    end
    return cache[mode]
  end,
}
