local cj = function()
  if YcVim.cmp.visible() then
    vim.schedule(YcVim.cmp.hide)
  end
  return require("nvim-autopairs").autopairs_cr()
end

return {
  "windwp/nvim-autopairs",
  event = "InsertEnter",
  keys = {
    { "<c-j>", cj, mode = "i", expr = true, replace_keycodes = false },
  },
  opts = {
    disable_filetype = { "snacks_input", "snacks_picker_input" },
    map_c_w = true,
  },
}
