-- 常用 快捷键
---@class YcVim.keys
local keys = {
  -- search
  pick_open = "<leader>o",
  pick_grep = "<leader>f", -- search use rg and fzf
  pick_lines = "<leader>b", -- search only in buffer use fzf
  pick_files = "<C-p>", -- 查文件
  pick_grep_word = "gw",
  pick_grep_word_cur_buf = "gW",
  pick_resume = "<leader>l",
  -- pick_buffers = "<leader>o", -- buffers 切换
  pick_cmd_history = "<leader>H",

  global_find_and_replace = "<leader>rr",
  buffer_find_and_replace = "<leader>R",

  -- op
  toggle_dir = "<Leader>n", -- 打开目录树
  toggle_dir_open_file = "<leader>N",
  toggle_symbol = "<Leader>t", -- symbol
  switch_source_header = "<Leader>c", -- cpp h 文件切换
  jump = "<Leader>e", -- 跳转
  select_ts = "<leader>;",
  --term
  toggle_term = "<C-t>", -- 打开/关闭内置终端
  open_cur_dir_term = "<leader>T", -- 打开/关闭内置终端(当前文件夹)
  toggle_mouse = "<leader>A",
  -- jump
  jump_to_next_qf = "]e",
  jump_to_prev_qf = "[e",

  -- lsp
  lsp_goto_declaration = "gD", -- 声明
  lsp_goto_definition = "gd", -- 定义
  lsp_goto_type_definition = "gy", -- 类型
  lsp_goto_references = "gr", -- 引用
  lsp_hover = "K", -- hover
  lsp_goto_impl = "<leader>i", -- 实现
  lsp_rename = "<leader>rn", -- 变量重命名
  lsp_signature_help = "<C-l>",
  lsp_format = "<leader><space>", -- 格式化
  lsp_code_action = "<leader>d", -- 代码修复提示
  lsp_err_goto_prev = "[g", -- 上个错误
  lsp_err_goto_next = "]g", -- 下个错误
  lsp_finder = "<A-d>",
  lsp_toggle_inlay_hint = "<leader>a",
  lsp_symbols = "<leader>s",
  lsp_global_symbols = "<leader>S",
  lsp_diagnostics = "<leader>G",

  -- debug 调试
  dbg_breakpoint = "<F1>",
  dbg_continue = "<F4>",
  dbg_step_over = "<F8>",
  dbg_step_into = "<F7>",
  dbg_eval = "<F5>",

  -- git
  git_status = "<leader>g",
  git_next_chunk = "]c",
  git_prev_chunk = "[c",
  git_logs = "<leader>hh",
  git_reset_chunk = "<leader>hu",
  git_preview_hunk = "<leader>hp",
  git_blame = "<leader>hl",
  git_diff_open = "<leader>ho",
  git_file_history = "<leader>hf",
}

---@param mode string|string[]
---@param key string|string[]
---@param action any
---@param buf integer?
keys.buf_map = function(mode, key, action, buf)
  local list = type(key) == "table" and key or { key }
  for _, k in ipairs(list) do
    vim.keymap.set(mode, k, action, { noremap = true, buf = buf or 0, silent = true })
  end
end

return keys
