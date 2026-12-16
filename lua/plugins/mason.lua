local mason = require('mason')
local utils = require('utils')

-- 配置 mason 插件
mason.setup({
  ui = {
    check_outdated_packages_on_open = false,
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
