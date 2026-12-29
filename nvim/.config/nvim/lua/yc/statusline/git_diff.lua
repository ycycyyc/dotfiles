-- 显示当前文件的 git 增删改行数（由 gitsigns 提供）
---@type yc.statusline.Section
return {
  name = "git_diff",
  -- GitSignsUpdate 为异步事件，需设置 redraw = true 主动触发状态栏重绘
  events = { { "BufEnter" }, { "User", pattern = "GitSignsUpdate", redraw = true } },
  update = function()
    local status = vim.b.gitsigns_status_dict or {}
    local parts = {} ---@type string[]
    for _, item in ipairs { { "+", status.added }, { "~", status.changed }, { "-", status.removed } } do
      if item[2] and item[2] > 0 then
        table.insert(parts, item[1] .. item[2])
      end
    end
    return YcVim.util.add_theme("StatusLineGitDiff", table.concat(parts, " "), "StatusLineNormal")
  end,
}
