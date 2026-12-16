---@class YcVim
---@field git YcVim.git
---@field env YcVim.env
---@field util YcVim.util
---@field lsp YcVim.lsp
---@field keys YcVim.keys
---@field rg YcVim.rg
---@field colors YcVim.colors
---@field cmp YcVim.cmp
---@field setup YcVim.Setup.SetUpFunc
YcVim = {}

setmetatable(YcVim, {
  __index = function(t, k)
    ---@diagnostic disable-next-line: no-unknown
    t[k] = require("yc.vim." .. k)
    return rawget(t, k)
  end,
})
