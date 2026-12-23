local close = function()
  vim.cmd "DiffviewClose"
  vim.cmd "silent! checktime"
  vim.notify "close diffview"
end

local keymaps = {
  { "n", "<leader>q", close, { desc = "Close diffview" } },
  { "n", "q", close, { desc = "Close diffview" } },
  { "n", "<esc>", close, { desc = "Close diffview" } },
  {
    "n",
    "]f",
    function()
      require("diffview.actions").select_next_entry()
    end,
    { desc = "Open the diff for the next file" },
  },
  {
    "n",
    "[f",
    function()
      require("diffview.actions").select_prev_entry()
    end,
    { desc = "Open the diff for the previous file" },
  },
}

local init = function()
  -- also covers views not opened through YcVim.git, e.g. a manual :DiffviewOpen
  vim.api.nvim_create_autocmd("User", {
    pattern = "DiffviewViewOpened",
    callback = YcVim.git.enter_diff_ui,
  })

  vim.api.nvim_create_autocmd("User", {
    pattern = "DiffviewViewClosed",
    callback = YcVim.git.leave_diff_ui,
  })
end

return {
  "dlyongemallo/diffview-plus.nvim",
  init = init,
  keys = {
    { YcVim.keys.git_file_history, YcVim.git.file_history },
    { YcVim.keys.git_diff_open, YcVim.git.diff_open },
  },
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewFocusFiles" },
  opts = {
    keymaps = {
      view = keymaps,
      file_panel = keymaps,
      file_history_panel = keymaps,
    },
    file_panel = {
      listing_style = "list", -- 可选值: 'list' 或 'tree'（默认为 'tree'）
      win_config = {
        position = "bottom",
        height = 14,
      },
    },
  },
}
