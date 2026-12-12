-- 启用字节码缓存加载器
vim.loader.enable()

-- 导入模块化配置
require('core.options')
require('core.keymaps')
require('core.autocmds')
require('plugins')
