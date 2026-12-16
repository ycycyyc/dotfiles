local init = function()
  vim.api.nvim_create_autocmd("User", {
    pattern = "DiffviewViewOpened",
    callback = function()
      vim.opt.termguicolors = true
    end,
  })

  vim.api.nvim_create_autocmd("User", {
    pattern = "DiffviewViewClosed",
    callback = function()
      vim.opt.termguicolors = false
    end,
  })

  YcVim.setup {
    initfuncs = {
      {
        { "DiffviewFiles", "DiffviewFileHistory" },
        function()
          local close = function()
            vim.cmd "DiffviewClose"
            vim.cmd "silent! checktime"
          end

          YcVim.keys.buf_map("n", "<leader>q", close)
          YcVim.keys.buf_map("n", "q", close)
          YcVim.keys.buf_map("n", "<esc>", close)
        end,
      },
    },
  }
end

return {
  "dlyongemallo/diffview-plus.nvim",
  init = init,
  keys = {
    {
      YcVim.keys.git_diff_file,
      function()
        local file = vim.fn.expand "%:~:."
        vim.cmd("DiffviewFileHistory " .. file)
      end,
    },
    {
      YcVim.keys.git_diff_open,
      ":DiffviewOpen<cr>",
    },
  },
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewFocusFiles" },
  opts = {
    file_panel = {
      win_config = {
        position = "bottom",
        height = 14,
      },
    },
  },
}
