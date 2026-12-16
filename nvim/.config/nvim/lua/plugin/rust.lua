local init = function()
  vim.g.rustaceanvim = {
    tools = {
      code_actions = {
        ui_select_fallback = true,
      },
    },
  }
end

return {
  "mrcjkb/rustaceanvim",
  ft = "rust",
  init = init,
}
