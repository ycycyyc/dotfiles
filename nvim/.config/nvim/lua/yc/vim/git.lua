---@class YcVim.git
local git = {}

---@param commit string?
git.commit_diff = function(commit)
  vim.notify("not support commit diff:" .. (commit or ""))
end

---@param file string
git.file_diff = function(file)
  vim.notify("not support file diff:" .. file)
end

---@param stdout string?
---@return string[]
local to_lines = function(stdout)
  local lines = vim.split(stdout or "", "\n")
  if lines[#lines] == "" then
    table.remove(lines)
  end
  return lines
end

---@param args string[]
---@param on_ok fun(lines: string[])
---@param on_err fun()?
local git_async = function(args, on_ok, on_err)
  vim.system({ "git", unpack(args) }, { text = true }, function(obj)
    vim.schedule(function()
      if obj.code ~= 0 then
        if on_err then
          on_err()
        end
        return
      end
      on_ok(to_lines(obj.stdout))
    end)
  end)
end

---@param args string[]
---@return string[]?
local git_sync = function(args)
  local obj = vim.system({ "git", unpack(args) }, { text = true }):wait()
  if obj.code ~= 0 then
    return nil
  end
  return to_lines(obj.stdout)
end

---@param on_ok fun(head: string)
---@param on_err fun()?
git.head_async = function(on_ok, on_err)
  git_async({ "rev-parse", "--abbrev-ref", "HEAD" }, function(res)
    on_ok(table.concat(res, "\n"))
  end, on_err)
end

---@return string
git.head = function()
  local res = git_sync { "rev-parse", "--abbrev-ref", "HEAD" }
  return res and res[1] or ""
end

---@param on_ok fun(gitpath: string)
---@param on_err fun()?
git.path_async = function(on_ok, on_err)
  git_async({ "rev-parse", "--git-dir" }, function(res)
    on_ok(table.concat(res, "\n"))
  end, on_err)
end

git.add_file = function()
  local file = vim.fn.expand "%:p"

  git_async({ "add", "--", file }, function()
    vim.notify("add file " .. file .. " success")
    vim.cmd "silent write" -- 写文件触发neogit状态的更新
  end, function()
    vim.notify("add file " .. file .. " failed", vim.log.levels.ERROR)
  end)
end

return git
