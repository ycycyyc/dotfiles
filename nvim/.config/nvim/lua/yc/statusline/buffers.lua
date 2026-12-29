local api, fn = vim.api, vim.fn
local util = YcVim.util

local MAX_NAME_WIDTH = 40 -- 非当前 buffer 文件名最大显示宽度
local MAX_CURRENT_WIDTH = 50 -- 当前 buffer 相对路径最大显示宽度，超过则退化为只显示文件名
local CURRENT_LABEL = "%{expand('%:~:.')}%m%h" -- 当前 buffer 默认展示：相对路径 + 修改标记 + 帮助标记
local TERMINAL_FILETYPES = { terminal = true, snacks_terminal = true }

-- 超过最大宽度时从左侧截断并补 "…"
---@param text string
---@param width integer
---@return string
local function truncate_left(text, width)
  local text_width = api.nvim_strwidth(text)
  if text_width <= width then
    return text
  end
  return "…" .. fn.strcharpart(text, text_width - width + 1, width - 1)
end

-- 提取 buffer 的纯文件名（basename）
---@param bufnr integer
---@return string
local function file_label(bufnr)
  local name = fn.fnamemodify(api.nvim_buf_get_name(bufnr), ":t")
  return name == "" and "[no name]" or truncate_left(name, MAX_NAME_WIDTH)
end

-- 渲染单个 buffer 项，格式："<空格>%#高亮# <bufnr> <label> %#StatusLineNormal#"
---@param bufnr integer
---@param label string
---@param is_current boolean
---@return string
local function render_item(bufnr, label, is_current)
  local group = is_current and "StatusLineBufferCurrent" or "StatusLineBuffer"
  return " " .. util.add_theme(group, bufnr .. " " .. label, "StatusLineNormal")
end

-- 收集所有已列出（buflisted）的 buffer，定位当前 buffer 的索引与展示标签
---@return integer[] bufs 已列出的 buffer 列表（若当前在终端里，也会临时插入其中）
---@return integer? index 当前 buffer 在列表中的下标
---@return string? label 当前 buffer 的展示文本
local function collect()
  local current = api.nvim_get_current_buf()
  local bufs = vim.tbl_filter(function(buf)
    return vim.bo[buf].buflisted
  end, api.nvim_list_bufs())

  local label = CURRENT_LABEL
  if not vim.tbl_contains(bufs, current) then
    -- 当前 buffer 不在 buflisted 中（例如 picker、help、oil）：
    -- 只有终端类型才临时加入列表显示为 "Terminal"，其余直接返回 nil 保留上次展示
    if not TERMINAL_FILETYPES[vim.bo[current].filetype] then
      return bufs, nil, nil
    end
    table.insert(bufs, current)
    table.sort(bufs)
    label = "Terminal"
  end

  -- 相对路径过长时退化为短文件名
  if util.evaluates_width(label) > MAX_CURRENT_WIDTH then
    label = file_label(current)
  end

  for i, buf in ipairs(bufs) do
    if buf == current then
      return bufs, i, label
    end
  end
  return bufs, nil, nil
end

---@type yc.statusline.Section
return {
  name = "buffers",
  flexible = true, -- 弹性模块：根据剩余空间动态决定显示多少个 buffer
  events = { { "BufEnter" }, { "BufAdd" }, { "BufDelete", delay = 50 }, { "VimResized" } },
  update = function(ctx)
    local bufs, index, label = collect()
    -- 当前不是普通文件也不是终端（如浮窗/picker）：返回 nil 保持原有 buffer 列表不变
    if not index or not label then
      return nil
    end

    -- 先放入当前 buffer，再按剩余宽度向左右两侧扩展
    local items = { render_item(bufs[index], label, true) }
    local used = util.evaluates_width(items[1])
    local budget = ctx.available_width()

    -- 尝试将第 i 个 buffer 加入列表；超出可用宽度时返回 false
    ---@param i integer
    ---@param append boolean true 追加到右侧末尾，false 插入到左侧头部
    ---@return boolean
    local function try_add(i, append)
      local item = render_item(bufs[i], file_label(bufs[i]), false)
      local width = util.evaluates_width(item)
      if used + width > budget then
        return false
      end
      used = used + width
      table.insert(items, append and #items + 1 or 1, item)
      return true
    end

    -- 从当前 buffer 出发，右一个、左一个交替向外扩展，直到撑满可用宽度或遍历完所有 buffer
    local left, right = index - 1, index + 1
    while left >= 1 or right <= #bufs do
      if right <= #bufs then
        if not try_add(right, true) then
          break
        end
        right = right + 1
      end
      if left >= 1 then
        if not try_add(left, false) then
          break
        end
        left = left - 1
      end
    end

    return table.concat(items)
  end,
}
