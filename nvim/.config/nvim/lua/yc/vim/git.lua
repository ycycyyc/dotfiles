---@class YcVim.git
local git = {}

---@param cmd string
local run = function(cmd)
  vim.notify("Run cmd: " .. cmd)
  vim.cmd(cmd)
end

---@param commit string?
git.commit_diff = function(commit)
  if not commit then
    vim.cmd "DiffviewOpen"
    return
  end

  if commit:find("^", 1, true) then
    vim.notify "it's first commit"
    run("DiffviewOpen " .. commit)
  else
    run("DiffviewOpen " .. commit .. "^!")
  end
end

---@param file string
git.file_diff = function(file)
  run("DiffviewOpen -- " .. file)
end

return git
