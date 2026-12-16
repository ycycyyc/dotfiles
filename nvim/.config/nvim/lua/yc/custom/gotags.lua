---@return string
---@return string
local function analyze()
  ---@type string
  local curline = vim.api.nvim_get_current_line()
  local struct_pos = string.find(curline, "struct")
  local type_pos = string.find(curline, "type")

  if struct_pos ~= nil and type_pos ~= nil then
    ---@type string[]
    local words = {}
    for w in string.gmatch(curline, "%S+") do
      table.insert(words, w)
    end
    return "-struct", words[2]
  else
    local cursor_pos = vim.api.nvim_win_get_cursor(0)
    local line_num = cursor_pos[1]
    return "-line", tostring(line_num)
  end
end

---@param op string
---@param ty string
local function run(op, ty)
  local file = vim.api.nvim_buf_get_name(0)
  local type, range = analyze()

  local cmd = { "gomodifytags", "-file", file, type, range, op, ty }
  local ok, obj = pcall(function()
    return vim.system(cmd, { text = true }):wait()
  end)
  if not ok then
    vim.notify("[gomodifytags] " .. tostring(obj), vim.log.levels.ERROR)
    return
  end

  if obj.code ~= 0 then
    local err = vim.trim(obj.stderr or "")
    vim.notify("[gomodifytags] " .. (err ~= "" and err or "Failed to format due to errors"), vim.log.levels.ERROR)
    return
  end

  local output = vim.split(obj.stdout or "", "\n")
  if output[#output] == "" then
    table.remove(output)
  end

  vim.api.nvim_buf_set_lines(0, 0, -1, false, output)
end

---@param tags string
local function add(tags)
  run("-add-tags", tags)
end

---@param tags string
local function remove(tags)
  run("-remove-tags", tags)
end

---@type YcVim.SetupOpt
local setup = {}

  -- stylua: ignore
setup.user_cmds = {
  { "GoAddTags", function(args) add(args["args"]) end, { nargs = "+" } },
  { "GoRemoveTags", function(args) remove(args["args"]) end, { nargs = "+" } },
}

YcVim.setup(setup)
