---@class YcVim.cmp
local cmp = {}

cmp.visible = function()
  ---@module 'blink.cmp'
  local blink = package.loaded["blink.cmp"]
  return blink ~= nil and blink.is_visible()
end

cmp.hide = function()
  ---@module 'blink.cmp'
  local blink = package.loaded["blink.cmp"]
  if blink then
    blink.hide()
  end
end

cmp.show = function()
  require("blink.cmp").show()
end

cmp.toggle = function()
  if cmp.visible() then
    cmp.hide()
  else
    cmp.show()
  end
end

cmp.snippet = {}

cmp.snippet.try_stop = function()
  ---@module 'luasnip'
  local ls = package.loaded["luasnip"]
  if not ls then
    return
  end
  if ls.session.current_nodes[vim.api.nvim_get_current_buf()] and not ls.session.jump_active then
    ls.unlink_current()
  end
end

return cmp
