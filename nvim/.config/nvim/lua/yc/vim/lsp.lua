---@class YcVim.lsp
local lsp = {}

local keys = YcVim.keys

---@alias YcVim.Lsp.Action [function|string, string?]
---@alias YcVim.Lsp.Keymaps table<string, YcVim.Lsp.Action|boolean>

local v_range_format = function()
  local pos = YcVim.util.get_visual_selection()

  local startl = math.min(pos[1], pos[2])
  local endl = math.max(pos[1], pos[2])

  vim.lsp.buf.format {
    range = {
      ["start"] = { startl - 1, 0 },
      ["end"] = { endl - 1, 0 },
    },
  }

  YcVim.util.feedkey("<esc>", "n")
end

---@type table<string, YcVim.Lsp.Keymaps>
local keymaps = {
  jdtls = {
    [keys.lsp_range_format] = { v_range_format, "x" },
  },
  clangd = {
    [keys.lsp_range_format] = { v_range_format, "x" },
    [keys.switch_source_header] = { ":LspClangdSwitchSourceHeader<cr>" },
  },
  ccls = {
    [keys.lsp_range_format] = { v_range_format, "x" },
    [keys.switch_source_header] = { ":LspCclsSwitchSourceHeader<cr>" },
  },
}

---@param _ vim.Diagnostic?
---@param bufnr integer
local open_diagnostic_float = function(_, bufnr)
  vim.diagnostic.open_float { bufnr = bufnr, scope = "cursor", focus = false }
end

---@return YcVim.Lsp.Keymaps
local default_lsp_keymap = function()
  return {
    [keys.lsp_goto_definition] = { lsp.action.definition },
    [keys.lsp_goto_references] = { lsp.action.references },
    [keys.lsp_impl] = { lsp.action.impl },
    [keys.lsp_code_action] = { lsp.action.code_action },
    [keys.lsp_goto_declaration] = { vim.lsp.buf.declaration },
    [keys.lsp_goto_type_definition] = { lsp.action.type },
    [keys.lsp_rename] = { vim.lsp.buf.rename },
    [keys.lsp_range_format] = { function() end, "x" },
    [keys.lsp_err_goto_prev] = {
      function()
        vim.diagnostic.jump { count = -1, on_jump = open_diagnostic_float }
      end,
    },
    [keys.lsp_err_goto_next] = {
      function()
        vim.diagnostic.jump { count = 1, on_jump = open_diagnostic_float }
      end,
    },
    [keys.lsp_signature_help] = {
      function()
        YcVim.cmp.hide()
        vim.lsp.buf.signature_help()
      end,
      "i",
    },
    [keys.lsp_toggle_inlay_hint] = {
      function()
        if vim.lsp.inlay_hint then
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled {})
        end
      end,
    },
  }
end

---@return lsp.ClientCapabilities
lsp.capabilities = function()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  ---@module 'blink.cmp'
  local blink = package.loaded["blink.cmp"]
  if blink then
    capabilities = blink.get_lsp_capabilities(capabilities)
  end

  return capabilities
end

lsp.action = {
  definition = vim.lsp.buf.definition,
  references = vim.lsp.buf.references,
  impl = vim.lsp.buf.implementation,
  code_action = vim.lsp.buf.code_action,
  type = vim.lsp.buf.type_definition,
  format = function()
    vim.lsp.buf.format { async = false }
    vim.cmd "silent write"
  end,
}

---@param bufnr integer
---@param lsp_keymap YcVim.Lsp.Keymaps?
lsp.buf_map = function(bufnr, lsp_keymap)
  lsp_keymap = vim.tbl_deep_extend("force", default_lsp_keymap(), lsp_keymap or {})

  ---@cast lsp_keymap YcVim.Lsp.Keymaps

  local buf_map = function(mode, key, action)
    vim.keymap.set(mode, key, action, { noremap = true, buf = bufnr, silent = true })
  end

  for key, action in pairs(lsp_keymap) do
    ---@cast action YcVim.Lsp.Action
    if action ~= false then
      local mode = action[2] or "n"
      buf_map(mode, key, action[1])
    end
  end
end

vim.lsp.log.set_level "OFF"

vim.diagnostic.config {
  underline = false,
  signs = false,
  virtual_text = {
    format = function(diagnostic)
      if diagnostic.source then
        return string.format("[%s] %s", diagnostic.source, diagnostic.message)
      end
      return diagnostic.message
    end,
  },
}

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id), "must have valid client")

    lsp.buf_map(bufnr, keymaps[client.name])

    local buf_map = function(mode, key, action)
      vim.keymap.set(mode, key, action, { noremap = true, buf = bufnr, silent = true })
    end

    if vim.tbl_contains({ "clangd", "ccls", "jsonls", "jdtls", "ruff", "clice" }, client.name) == true then
      vim.api.nvim_buf_create_user_command(bufnr, "Format", lsp.action.format, { desc = "format file" })
    elseif vim.tbl_contains({ "gopls", "stylua" }, client.name) then
      buf_map("n", keys.lsp_format, lsp.action.format)
    end

    -- disable Hover in favor of 'Pyright'
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    if client.name == "clice" then
      client.server_capabilities.semanticTokensProvider = nil
    end

    -- disable format in favor of 'stylua'
    if vim.tbl_contains({ "lua_ls", "emmylua_ls" }, client.name) == true then
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end
  end,
})

for _, map in ipairs {
  { "n", "grr" },
  { "n", "grt" },
  { "n", "gri" },
  { "n", "gra" },
  { "x", "gra" },
  { "n", "grn" },
  { "n", "grx" },
  { "n", "]d" },
  { "n", "[d" },
} do
  pcall(vim.keymap.del, map[1], map[2])
end

return lsp
