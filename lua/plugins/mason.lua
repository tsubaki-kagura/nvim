local utils = require('utils')

-- 必需依赖
local dependencies = { 'wget', 'unzip', 'gzip' }
if vim.fn.has('win64') == 1 then
  table.insert(dependencies, '7z')
end

-- 必需依赖检测
if not utils.dependencies_check('mason', dependencies) then return end

local mason = require('mason')

-- 配置 mason 插件
mason.setup({
  ui = {
    backdrop = 100,
    icons = {
      package_installed = '✓',
      package_pending = '➜',
      package_uninstalled = '✗'
    },
    keymaps = {
      toggle_package_expand = 'o',
      uninstall_package = 'x',
      toggle_package_install_log = 'o',
    },
  },
})

-- 自定义打开 Mason 控制台的按键映射
utils.create_keymaps('n', {
  ['<leader>mc'] = { rhs = vim.cmd.Mason, desc = '打开 Mason 控制台' },
})
