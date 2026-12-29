vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2
vim.opt_local.sw = 2
vim.opt_local.expandtab = true -- 在插入模式下，会把按 Tab 键所插入的 tab 字符替换为合适数目的空格。如果确实要插入 tab 字符，需要按 CTRL-V 键，再按 Tab 键
-- Don't have `o` add a comment
vim.opt_local.formatoptions:remove "o"
