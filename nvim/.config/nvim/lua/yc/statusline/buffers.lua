local api, fn = vim.api, vim.fn
local util = YcVim.util

local MAX_NAME_WIDTH = 40
local MAX_CURRENT_WIDTH = 50
local CURRENT_LABEL = "%{expand('%:~:.')}%m%h"
local TERMINAL_FILETYPES = { terminal = true, snacks_terminal = true }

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

---@param bufnr integer
---@return string
local function file_label(bufnr)
  local name = fn.fnamemodify(api.nvim_buf_get_name(bufnr), ":t")
  return name == "" and "[no name]" or truncate_left(name, MAX_NAME_WIDTH)
end

---@param bufnr integer
---@param label string
---@param is_current boolean
---@return string
local function render_item(bufnr, label, is_current)
  local group = is_current and "StatusLineBufferCurrent" or "StatusLineBuffer"
  return " " .. util.add_theme(group, bufnr .. " " .. label, "StatusLineNormal")
end

---@return integer[] listed buffers, including the current terminal if any
---@return integer? index of the current buffer
---@return string? label for the current buffer
local function collect()
  local current = api.nvim_get_current_buf()
  local bufs = vim.tbl_filter(function(buf)
    return vim.bo[buf].buflisted
  end, api.nvim_list_bufs())

  local label = CURRENT_LABEL
  if not vim.tbl_contains(bufs, current) then
    if not TERMINAL_FILETYPES[vim.bo[current].filetype] then
      return bufs, nil, nil
    end
    table.insert(bufs, current)
    table.sort(bufs)
    label = "Terminal"
  end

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
  flexible = true,
  events = { { "BufEnter" }, { "BufAdd" }, { "BufDelete", delay = 50 } },
  update = function(ctx)
    local bufs, index, label = collect()
    -- not a listed buffer (e.g. a picker or help window): keep showing the previous list
    if not index or not label then
      return nil
    end

    local items = { render_item(bufs[index], label, true) }
    local used = util.evaluates_width(items[1])
    local budget = ctx.available_width()

    ---@param i integer
    ---@param append boolean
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

    -- grow outwards from the current buffer, alternating right and left, until the space runs out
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
