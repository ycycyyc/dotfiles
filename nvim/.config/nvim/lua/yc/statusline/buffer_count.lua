---@type yc.statusline.Section
return {
  name = "buffer_count",
  events = { { "BufEnter" }, { "BufAdd" }, { "BufDelete", delay = 50 } },
  update = function()
    local count = #vim.tbl_filter(function(buf)
      return vim.bo[buf].buflisted
    end, vim.api.nvim_list_bufs())
    return YcVim.util.add_theme("StatusLineBufferCount", " " .. count .. " Buffer(s) ", "StatusLineNormal")
  end,
}
