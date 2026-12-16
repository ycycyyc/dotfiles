---@class yc.statusline.Event
---@field [1] string autocmd event
---@field pattern? string
---@field delay? integer ms to wait before updating, for events fired before state settles (e.g. BufDelete)

---@class yc.statusline.Context
---@field available_width fun(): integer width left for flexible sections

---@class yc.statusline.Section
---@field name string
---@field text? string static content, never updated
---@field events? yc.statusline.Event[] autocmds that trigger `update`
---@field update? fun(ctx: yc.statusline.Context): string? returning nil keeps the previous content
---@field flexible? boolean excluded from `available_width` (e.g. "%=" which measures as the full width)

local M = {}

local PADDING = 10

---@type yc.statusline.Section[]
local sections = {
  require "yc.statusline.mode",
  require "yc.statusline.git_branch",
  require "yc.statusline.git_diff",
  { name = "align", text = "%=", flexible = true },
  require "yc.statusline.buffers",
  { name = "align", text = "%=", flexible = true },
  require "yc.statusline.position",
  require "yc.statusline.buffer_count",
}

local contents = {} ---@type string[]
local stats = {} ---@type { count: integer, ns: integer }[]
local pending = {} ---@type table<integer, boolean>

---@type yc.statusline.Context
local ctx = {
  available_width = function()
    local used = 0
    for i, section in ipairs(sections) do
      if not section.flexible then
        used = used + YcVim.util.evaluates_width(contents[i])
      end
    end
    return vim.o.columns - PADDING - used
  end,
}

---@param i integer
local function update(i)
  local start = vim.uv.hrtime()
  local text = sections[i].update(ctx)
  if text then
    contents[i] = text
  end
  stats[i].count = stats[i].count + 1
  stats[i].ns = stats[i].ns + (vim.uv.hrtime() - start)
end

---@param i integer
---@param delay integer
local function update_later(i, delay)
  if pending[i] then
    return
  end
  pending[i] = true
  vim.defer_fn(function()
    pending[i] = false
    update(i)
    vim.cmd.redrawstatus()
  end, delay)
end

local function update_all()
  for i, section in ipairs(sections) do
    if section.update then
      update(i)
    end
  end
  vim.opt.statusline = "%!v:lua.require'yc.statusline'.render()"
end

---@return string
M.render = function()
  return table.concat(contents)
end

local group = vim.api.nvim_create_augroup("YcStatusline", { clear = true })

for i, section in ipairs(sections) do
  contents[i] = section.text or ""
  stats[i] = { count = 0, ns = 0 }
  for _, event in ipairs(section.events or {}) do
    vim.api.nvim_create_autocmd(event[1], {
      group = group,
      pattern = event.pattern,
      callback = function()
        if event.delay then
          update_later(i, event.delay)
        else
          update(i)
        end
      end,
    })
  end
end

update_all()

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "LineRefresh",
  callback = function()
    vim.schedule(update_all)
  end,
})

vim.api.nvim_create_user_command("ShowLineStats", function()
  local lines = {} ---@type string[]
  for i, section in ipairs(sections) do
    local s = stats[i]
    if section.update then
      local avg = s.count > 0 and s.ns / s.count / 1e6 or 0
      table.insert(lines, string.format("%-13s updates: %-6d avg: %.3fms", section.name, s.count, avg))
    end
  end
  vim.notify(table.concat(lines, "\n"))
end, {})

return M
