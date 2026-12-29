---@class yc.statusline.Event
---@field [1] string autocmd 事件名
---@field pattern? string 事件匹配模式（如 User 事件的 pattern）
---@field delay? integer 延迟更新毫秒数，用于事件触发时状态尚未稳定的场景（如 BufDelete）
---@field redraw? boolean 更新后是否主动触发 redrawstatus（如异步 User 事件）

---@class yc.statusline.Context
---@field available_width fun(): integer 计算给弹性模块（如 buffers）剩余的可用宽度

---@class yc.statusline.Section
---@field name string 模块名称（用于 ShowLineStats 展示）
---@field text? string 静态内容，初始化后不再通过 update 刷新
---@field events? yc.statusline.Event[] 触发 update 的 autocmd 事件列表
---@field update? fun(ctx: yc.statusline.Context): string? 返回 nil 表示保留旧内容不变
---@field flexible? boolean 是否为弹性模块，不计入 available_width 的已用宽度（如 "%=" 和 buffers）

local M = {}

-- 预留给左右边距/误差的缓冲宽度，避免 buffers 刚好撑爆状态栏
local PADDING = 10

-- 状态栏各模块按从左到右的顺序排列
---@type yc.statusline.Section[]
local sections = {
  require "yc.statusline.mode",
  require "yc.statusline.git_branch",
  require "yc.statusline.git_diff",
  { name = "align", text = "%=", flexible = true }, -- 居中对齐占位
  require "yc.statusline.buffers",
  { name = "align", text = "%=", flexible = true }, -- 居中对齐占位
  require "yc.statusline.position",
  require "yc.statusline.buffer_count",
}

local contents = {} ---@type string[] 每个模块当前缓存的渲染字符串
local stats = {} ---@type { count: integer, ns: integer, max_ns: integer }[] 性能统计
local pending = {} ---@type table<integer, boolean> 标记某个模块是否已有待执行的延迟更新（防抖）

---@type yc.statusline.Context
local ctx = {
  -- 计算剩余可用宽度 = 终端总列数 - 缓冲宽度 - 所有非弹性模块占用宽度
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

-- 刷新第 i 个模块的缓存内容，并记录耗时；返回内容是否发生变化
---@param i integer
---@return boolean changed
local function update(i)
  local start = vim.uv.hrtime()
  local text = sections[i].update(ctx)
  local changed = text ~= nil and text ~= contents[i]
  if changed then
    contents[i] = text
  end
  local elapsed = vim.uv.hrtime() - start
  stats[i].count = stats[i].count + 1
  stats[i].ns = stats[i].ns + elapsed
  if elapsed > stats[i].max_ns then
    stats[i].max_ns = elapsed
  end
  return changed
end

-- 延迟更新第 i 个模块（带防抖），用于 BufDelete 等事件触发时尚未彻底更新状态的场景
-- 因为跑在异步定时器里，内容变化后需要手动调用 redrawstatus 通知 Neovim 重绘
---@param i integer
---@param delay integer
local function update_later(i, delay)
  if pending[i] then
    return
  end
  pending[i] = true
  vim.defer_fn(function()
    pending[i] = false
    if update(i) then
      vim.cmd.redrawstatus()
    end
  end, delay)
end

-- 供 vim.opt.statusline 调用的入口：直接拼接各模块缓存，零重计算
---@return string
M.render = function()
  return table.concat(contents)
end

local group = vim.api.nvim_create_augroup("YcStatusline", { clear = true })

-- 初始化每个模块的缓存，并注册对应的 autocmd
for i, section in ipairs(sections) do
  contents[i] = section.text or ""
  stats[i] = { count = 0, ns = 0, max_ns = 0 }
  for _, event in ipairs(section.events or {}) do
    vim.api.nvim_create_autocmd(event[1], {
      group = group,
      pattern = event.pattern,
      callback = function()
        if event.delay then
          update_later(i, event.delay)
        elseif update(i) and event.redraw then
          vim.cmd.redrawstatus()
        end
      end,
    })
  end
end

-- 启动时先主动计算一次所有动态模块的初始内容
for i, section in ipairs(sections) do
  if section.update then
    update(i)
  end
end

-- 只需设置一次 statusline 表达式，后续由 Neovim 在重绘时自动调用 render()
vim.opt.statusline = "%!v:lua.require'yc.statusline'.render()"

-- 调试命令：查看各动态模块的更新次数、平均耗时与单次最大耗时
vim.api.nvim_create_user_command("ShowLineStats", function()
  local lines = {} ---@type string[]
  for i, section in ipairs(sections) do
    local s = stats[i]
    if section.update then
      local avg = s.count > 0 and s.ns / s.count / 1e6 or 0
      local max = s.max_ns / 1e6
      table.insert(lines, string.format("%-13s updates: %-6d avg: %.3fms  max: %.3fms", section.name, s.count, avg, max))
    end
  end
  vim.notify(table.concat(lines, "\n"))
end, {})

return M
