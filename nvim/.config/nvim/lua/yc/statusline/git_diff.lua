---@type yc.statusline.Section
return {
  name = "git_diff",
  events = { { "BufEnter" }, { "User", pattern = "GitSignsUpdate" } },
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
