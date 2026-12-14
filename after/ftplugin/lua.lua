local buf = vim.api.nvim_get_current_buf()

-- 定义守卫, 防止回退命令重复添加
if vim.b[buf].did_ftplugin_lua then return end
vim.b[buf].did_ftplugin_lua = true

-- 导入封装了相关逻辑的函数
require('utils').use_2_space_indent(buf)

