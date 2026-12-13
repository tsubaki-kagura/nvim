-- 构建并设置回退命令
local prev_undo_ftplugin = vim.b.undo_ftplugin or ''
local separator = prev_undo_ftplugin ~= '' and '\n ' or ''
local undo_ftplugin = 'setlocal tabstop=' .. vim.bo.tabstop
vim.b.undo_ftplugin = prev_undo_ftplugin .. separator .. undo_ftplugin

-- 覆写局部选项
vim.bo.tabstop = 2
