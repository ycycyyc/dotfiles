---@class YcVim.rg
local rg = {}

---@type string[]
local rgCmdArgs = {
  "rg",
  "-H",
  "--hidden",
  "--column",
  "--line-number",
  "--no-heading",
  "--glob=!.git/",
  "--color=always",
  "--smart-case",
  "-F", --  regex = false
}

---@class YcVim.Finder
---@field islive boolean
---@field limit number
---@field words string[]
---@field query string
---@field filepath string|nil
---@field fts string[]
local Finder = {}
Finder.__index = Finder

---@param args table
---@return YcVim.Finder
function Finder:new(args)
  local o = {
    query = args["args"],
    words = args["fargs"],
    filepath = nil,
    islive = false,
    limit = 1024 * 100,
    fts = {},
  }
  return setmetatable(o, self)
end

---@type table<string, string[]>
local filetypes = {
  ["cpp"] = { "c", "cpp" },
  ["c"] = { "c", "cpp" },
}

---@param raw string
---@return { word: string, start: integer, stop: integer }[]
local tokenize = function(raw)
  local tokens = {}
  local pos = 1
  while true do
    local s, e = raw:find("%S+", pos)
    if not s then
      break
    end
    table.insert(tokens, { word = raw:sub(s, e), start = s, stop = e })
    pos = e + 1
  end
  return tokens
end

function Finder:parse()
  local raw = self.query
  local tokens = tokenize(raw)
  local removed = {} ---@type table<integer, boolean>
  local i = 1
  while i <= #tokens do
    local word = tokens[i].word
    local nxt = tokens[i + 1] and tokens[i + 1].word
    if word == "-t" and nxt then
      vim.list_extend(self.fts, filetypes[nxt] or { nxt })
      removed[i] = true
      removed[i + 1] = true
      i = i + 1
    elseif word == "--" and nxt then
      self.filepath = nxt
      removed[i] = true
      removed[i + 1] = true
      i = i + 1
    elseif word == "-i" then
      self.islive = true
      removed[i] = true
    elseif word == "-nolimit" then
      self.limit = math.huge
      vim.notify "grep `text` -nolimit"
      removed[i] = true
    end
    i = i + 1
  end

  -- remove option tokens together with their trailing whitespace, keep the query's own spacing intact
  local parts = {}
  local pos = 1
  for idx, token in ipairs(tokens) do
    if removed[idx] then
      local e = token.stop
      while e < #raw and raw:sub(e + 1, e + 1):match "%s" do
        e = e + 1
      end
      table.insert(parts, raw:sub(pos, token.start - 1))
      pos = e + 1
    end
  end
  table.insert(parts, raw:sub(pos))
  self.query = table.concat(parts):gsub("^%s+", ""):gsub("%s+$", "")

  if self.query == "" then
    self.islive = true
  end
end

---@param live_grep fun(f: YcVim.Finder)
---@param grep fun(f: YcVim.Finder)
function Finder:run(live_grep, grep)
  -- 解析命令行工具
  self:parse()

  -- live_grep or grep
  local find = grep -- 默认使用grep
  if self.islive then
    find = live_grep
  end

  find(self)
end

---@return string
function Finder:cmd()
  local cmd = {} ---@type string[]

  for _, arg in ipairs(rgCmdArgs) do
    table.insert(cmd, arg)
  end

  -- 生成最后的rg cmd
  -- 文件名
  for _, ft in ipairs(self.fts) do
    table.insert(cmd, "-t")
    table.insert(cmd, ft)
  end

  return table.concat(cmd, " ")
end

---@param live_grep fun(f: YcVim.Finder)
---@param grep fun(f: YcVim.Finder)
---@return fun(args: table)
rg.run = function(live_grep, grep)
  return function(args)
    Finder:new(args):run(live_grep, grep)
  end
end

return rg
