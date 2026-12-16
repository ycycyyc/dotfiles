---Returns the gomodifytags selector for the current cursor position:
---`-struct <name>` when the cursor is on a `type X struct` line, otherwise `-line <row>`.
---@return string flag
---@return string value
local function get_target()
  local line = vim.api.nvim_get_current_line()
  local name = line:match "^%s*type%s+([%w_]+)"
  if name and line:find "%f[%w]struct%f[%W]" then
    return "-struct", name
  end
  return "-line", tostring(vim.api.nvim_win_get_cursor(0)[1])
end

---@param op string e.g. "-add-tags"
---@param tags string comma separated tag names
local function run(op, tags)
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    vim.notify("[gomodifytags] buffer has no file name", vim.log.levels.ERROR)
    return
  end
  if vim.fn.executable "gomodifytags" ~= 1 then
    vim.notify("[gomodifytags] gomodifytags not found in PATH", vim.log.levels.ERROR)
    return
  end
  if vim.bo.modified and not pcall(vim.cmd, "silent update") then
    vim.notify("[gomodifytags] failed to save buffer", vim.log.levels.ERROR)
    return
  end

  local flag, value = get_target()
  local cmd = { "gomodifytags", "-file", file, flag, value, op, tags }
  local ok, obj = pcall(function()
    return vim.system(cmd, { text = true, cwd = vim.uv.cwd() }):wait()
  end)

  if not ok then
    vim.notify("[gomodifytags] " .. tostring(obj), vim.log.levels.ERROR)
    return
  end
  if obj.code ~= 0 then
    local err = vim.trim(obj.stderr or "")
    vim.notify("[gomodifytags] " .. (err ~= "" and err or "failed to modify tags"), vim.log.levels.ERROR)
    return
  end

  local cursor = vim.api.nvim_win_get_cursor(0)
  local output = vim.split(obj.stdout or "", "\n", { plain = true })
  if output[#output] == "" then
    table.remove(output)
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, output)
  if #output > 0 then
    vim.api.nvim_win_set_cursor(0, { math.min(cursor[1], #output), cursor[2] })
  end
end

local common_tags = { "json", "yaml", "xml", "form", "db", "validate", "mapstructure" }

---@type YcVim.SetupOpt
YcVim.setup {
  user_cmds = {
    {
      "GoAddTags",
      function(args)
        run("-add-tags", table.concat(args.fargs, ","))
      end,
      {
        nargs = "+",
        complete = function()
          return common_tags
        end,
      },
    },
    {
      "GoRemoveTags",
      function(args)
        run("-remove-tags", table.concat(args.fargs, ","))
      end,
      {
        nargs = "+",
        complete = function()
          return common_tags
        end,
      },
    },
  },
}
