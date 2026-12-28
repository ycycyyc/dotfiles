return {
  "lewis6991/gitsigns.nvim",
  event = "User FilePost",
  keys = {
    {
      YcVim.keys.git_blame,
      function()
        vim.cmd "Gitsigns blame"
        vim.cmd "set termguicolors"
      end,
    },
  },
  opts = {
    signs = {
      add = { text = "+" },
      change = { text = "~" },
      delete = { text = "-" },
      topdelete = { text = "‾" },
      changedelete = { text = "_" },
    },
    signs_staged_enable = false,
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buf = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      map("n", YcVim.keys.git_next_chunk, function()
        if vim.wo.diff then
          return "]c"
        end
        vim.schedule(function()
          gs.nav_hunk "next" -- 原为 gs.next_hunk()
        end)
        return "<Ignore>"
      end, { expr = true })

      map("n", YcVim.keys.git_prev_chunk, function()
        if vim.wo.diff then
          return "[c"
        end
        vim.schedule(function()
          gs.nav_hunk "prev" -- 原为 gs.prev_hunk()
        end)
        return "<Ignore>"
      end, { expr = true })

      map("n", YcVim.keys.git_reset_chunk, gs.reset_hunk)
      map("n", YcVim.keys.git_preview_hunk, gs.preview_hunk)
    end,
  },
}
