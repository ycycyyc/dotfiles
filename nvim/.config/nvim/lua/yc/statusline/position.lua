---@type yc.statusline.Section
return {
  name = "position",
  text = YcVim.util.add_theme("StatusLinePosition", " %l of %L ", "StatusLineNormal"),
}
