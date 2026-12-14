local bm = require('buffer_manager')
local bmui = require('buffer_manager.ui')
local utils = require('utils')
local popup = require('plenary.popup')

-- 配置 buffer_manager 插件
bm.setup({
  select_menu_item_commands = {
    edit = { key = 'l', command = 'edit' },
    vertical_split_edit = { key = '<m-l>', command = 'vertical split' },
    split_edit = { key = '<m-j>', command = 'split' },
  },
  highlight = 'Normal:BufferManager',
  order_buffers = 'lastused',
  toggle_key_bindings = { 'q', '<esc>' },
  win_position = { h = 0.5, v = 0.4 }
})

-- 快捷打开 buffer manager
utils.create_keymaps('n', {
  ['<leader><space>'] = { rhs = bmui.toggle_quick_menu, desc = '打开缓冲区管理器' }
})

-- 自定义 popup 的标题高亮
local create = popup.create
popup.create = function(what, opts)
  if opts and opts.title then
    opts = vim.tbl_extend('force', opts, { titlehighlight = 'FloatTitle' })
  end
  return create(what, opts)
end
