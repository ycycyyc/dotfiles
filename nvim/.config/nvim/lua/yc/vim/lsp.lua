---@class YcVim.lsp
local lsp = {}

local keys = YcVim.keys

---@param _ vim.Diagnostic?
---@param bufnr integer
local open_diagnostic_float = function(_, bufnr)
  vim.diagnostic.open_float { bufnr = bufnr, scope = "cursor", focus = false }
end

--- [key, action, mode]
---@alias YcVim.Lsp.Keymap [string, function|string|nil, string|string[]|nil]

---@type YcVim.Lsp.Keymap[]
lsp.default_keymaps = {

  -- 默认keybinding, 可以被其他插件或者自定义的客户端修改
  { keys.lsp_goto_definition, vim.lsp.buf.definition },
  { keys.lsp_goto_references, vim.lsp.buf.references },
  { keys.lsp_goto_impl, vim.lsp.buf.implementation },
  { keys.lsp_goto_type_definition, vim.lsp.buf.type_definition },

  { keys.lsp_goto_declaration, vim.lsp.buf.declaration },
  { keys.lsp_rename, vim.lsp.buf.rename },
  {
    keys.lsp_err_goto_prev,
    function()
      vim.diagnostic.jump { count = -1, on_jump = open_diagnostic_float }
    end,
  },
  {
    keys.lsp_err_goto_next,
    function()
      vim.diagnostic.jump { count = 1, on_jump = open_diagnostic_float }
    end,
  },
  { keys.lsp_code_action, vim.lsp.buf.code_action },
  {
    keys.lsp_signature_help,
    function()
      YcVim.cmp.hide()
      vim.lsp.buf.signature_help()
    end,
    "i",
  },
  {
    keys.lsp_toggle_inlay_hint,
    function()
      if vim.lsp.inlay_hint then
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled {})
      end
    end,
  },
}

---@type YcVim.Lsp.Keymap[]
lsp.plugin_keymaps = {}

---@param bufnr integer
---@param ls_keymaps? YcVim.Lsp.Keymap[] per-client keymaps, highest priority
lsp.buf_map = function(bufnr, ls_keymaps)
  ---@type YcVim.Lsp.Keymap[]
  local keymaps = vim.list_extend({}, ls_keymaps or {})

  vim.list_extend(keymaps, YcVim.lsp.plugin_keymaps)
  vim.list_extend(keymaps, YcVim.lsp.default_keymaps)

  local seen = {} ---@type table<string, boolean>
  for _, keymap in ipairs(keymaps) do
    local key = keymap[1]
    local action = keymap[2]
    local raw_modes = keymap[3]

    local modes ---@type string[]

    if type(raw_modes) == "table" then
      modes = raw_modes
    else
      modes = { raw_modes or "n" }
    end

    for _, mode in ipairs(modes) do
      local id = mode .. "\0" .. key
      if not seen[id] then
        seen[id] = true
        if action then
          vim.keymap.set(mode, key, action, { buf = bufnr, silent = true })
        end
      else
        vim.notify("has seen: " .. vim.inspect(id))
      end
    end
  end
end

local v_range_format = function()
  local pos = YcVim.util.get_visual_selection()

  local startl = math.min(pos[1], pos[2])
  local endl = math.max(pos[1], pos[2])
  local end_line = vim.api.nvim_buf_get_lines(0, endl - 1, endl, true)[1] or ""

  vim.lsp.buf.format {
    async = false,
    range = {
      ["start"] = { startl, 0 },
      ["end"] = { endl, #end_line },
    },
  }

  YcVim.util.feedkey("<esc>", "n")
end

local format = function()
  vim.lsp.buf.format { async = false }
  vim.cmd "silent write"
end

---@type table<string, YcVim.Lsp.Keymap[]>
local keymaps = {
  gopls = { { keys.lsp_format, format } },
  stylua = { { keys.lsp_format, format } },
  jdtls = { { keys.lsp_format, v_range_format, "x" } },
  clangd = {
    { keys.switch_source_header, ":LspClangdSwitchSourceHeader<cr>" },
    { keys.lsp_format, v_range_format, "x" },
  },
  ccls = {
    { keys.switch_source_header, ":LspCclsSwitchSourceHeader<cr>" },
    { keys.lsp_format, v_range_format, "x" },
  },
  clice = {
    { keys.switch_source_header, ":LspCliceSwitchSourceHeader<cr>" },
  },
}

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

    if vim.tbl_contains({ "clangd", "ccls", "jsonls", "jdtls", "ruff", "clice" }, client.name) then
      vim.api.nvim_buf_create_user_command(bufnr, "Format", format, { desc = "format file" })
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
