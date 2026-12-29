local env = YcVim.env

---@type table<string, table>
local servers = {}

--- @brief: go
if vim.fn.executable "gopls" == 1 then
  servers.gopls = {
    settings = {
      gopls = {
        semanticTokens = env.semantic_token,
        experimentalPostfixCompletions = true,
        usePlaceholders = env.usePlaceholders,
        analyses = {
          unusedparams = true,
          shadow = true,
          nilness = true,
          printf = true,
          unusedwrite = true,
          fieldalignment = false,
        },
        hints = {
          assignVariableTypes = env.inlayhint,
          compositeLiteralFields = env.inlayhint,
          compositeLiteralTypes = env.inlayhint,
          constantValues = env.inlayhint,
          functionTypeParameters = env.inlayhint,
          parameterNames = env.inlayhint,
          rangeVariableTypes = env.inlayhint,
        },
        -- staticcheck = true, -- go1.18不支持 gopls 0.14.2
      },
    },
  }
end

--- @brief: proto
if vim.fn.executable "protols" == 1 then
  servers.protols = {}
end

if vim.fn.executable "bash-language-server" == 1 then
  servers.bashls = {}
end

--- @brief: json
if vim.fn.executable "vscode-json-language-server" == 1 then
  servers.jsonls = {}
end

--- @brief: typescript/javascript
if vim.fn.executable "tsc" == 1 then
  servers.tsc = {}
elseif vim.fn.executable "vtsls" == 1 then
  servers.vtsls = {} -- npm install -g @vtsls/language-server
end

---@type integer | string
local clangd_cpu_cores = math.max(1, math.floor(vim.uv.available_parallelism() / 2))
if vim.env.CLANGD_CPU_CORES and vim.env.CLANGD_CPU_CORES ~= "" then
  clangd_cpu_cores = vim.env.CLANGD_CPU_CORES
end

--- @brief: c/cpp
if vim.env.CPP_LS_PREFER_CLICE and vim.fn.executable "clice" == 1 then
  servers.clice = {}
elseif vim.env.CPP_LS_PREFER_CCLS and vim.fn.executable "ccls" == 1 then
  servers.ccls = {}
elseif vim.fn.executable "clangd" == 1 then
  servers.clangd = {
    cmd = {
      "clangd",
      "-j=" .. clangd_cpu_cores,
      "--completion-style=detailed",
      "--header-insertion=iwyu",
      "--pch-storage=memory",
      env.usePlaceholders and "--function-arg-placeholders=1" or "--function-arg-placeholders=0",
    },
  }
end

--- @brief: lua
--- prefer emmylua_ls when $LUA_LS_PREFER_EMMYLUA is set or lua-language-server is unavailable
local has_emmylua = vim.fn.executable "emmylua_ls" == 1
local has_luals = vim.fn.executable "lua-language-server" == 1
if has_emmylua or has_luals then
  local lua_server = has_emmylua and (vim.env.LUA_LS_PREFER_EMMYLUA or not has_luals) and "emmylua_ls" or "lua_ls"
  servers[lua_server] = {}
end

if vim.fn.executable "stylua" == 1 then
  servers.stylua = {}
end

--- @brief: python
if vim.env.PY_LS_PREFER_PYRIGHT and vim.fn.executable "pyright" == 1 then
  servers.pyright = {
    single_file_support = true,
  }
elseif vim.fn.executable "ty" == 1 then
  servers.ty = {}
end

if vim.fn.executable "ruff" == 1 then
  servers.ruff = {}
end

-- install lsp-server from
-- https://github.com/neovim/nvim-lspconfig/blob/master/CONFIG.md
return {
  "neovim/nvim-lspconfig",
  event = "User FilePost",
  config = function()
    for name, opt in pairs(servers) do
      vim.lsp.config(name, vim.tbl_deep_extend("error", opt, { capabilities = YcVim.lsp.capabilities() }))
      vim.lsp.enable(name)
    end
    vim.api.nvim_create_user_command("LspInfo", ":vertical checkhealth vim.lsp", {})
  end,
}
