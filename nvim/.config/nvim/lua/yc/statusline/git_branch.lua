---@type yc.statusline.Section
return {
  name = "git_branch",
  text = YcVim.util.add_theme("StatusLineGitBranch", " %{get(g:,'gitsigns_head','')} ", "StatusLineNormal"),
}
