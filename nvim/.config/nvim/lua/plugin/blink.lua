local plugin = {
  "saghen/blink.cmp",
  dependencies = {
    {
      "saghen/blink.lib",
    },
    {
      "L3MON4D3/LuaSnip",
      version = "v2.*",
      build = "make install_jsregexp",
      lazy = true,

      config = function(_, opts)
        local luasnip = require "luasnip"

        ---@diagnostic disable: undefined-field
        luasnip.setup(opts)

        require("luasnip.loaders.from_vscode").lazy_load {
          paths = vim.fn.stdpath "config" .. "/snippets",
        }
      end,
    },
  },
}

plugin.opts = {
  keymap = {
    ["<cr>"] = { "select_and_accept", "fallback" },
    ["<c-y>"] = { "select_and_accept", "fallback" },
    ["<C-n>"] = { "select_next", "show", "fallback" },
    ["<C-e>"] = {
      function()
        require("blink.cmp").hide()
        YcVim.util.i_move_to_end()
      end,
    },
  },
  enabled = function()
    return not vim.tbl_contains({ "dap-repl" }, vim.bo.filetype)
  end,
  cmdline = { enabled = false },
  snippets = { preset = "luasnip" },
  completion = {
    menu = {
      -- redrawing the menu on every keystroke is ~2.7KB of terminal output per char over ssh
      auto_show_delay_ms = 150,
      border = "none",
      draw = {
        columns = { { "label", "label_description", gap = 2 }, { "kind_icon", "kind", gap = 2 } },
      },
    },
  },
}

if 1 == vim.fn.executable "cargo" then
  plugin.build = function()
    require("blink.cmp").build():pwait()
  end
  plugin.opts.fuzzy = { implementation = "rust" }
else
  plugin.opts.fuzzy = { implementation = "lua" }
  vim.notify "blink.cmp use LUA implementation"
end

return plugin
