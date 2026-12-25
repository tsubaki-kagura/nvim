local utils = require('utils')

-- 定义 <leader> 和 <localleader> 为 <space>
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- 自定义按键映射创建函数
local create_keymaps = utils.create_keymaps

-- 定义 insert 模式下的按键映射
create_keymaps('i', {
  jk = { rhs = '<esc>', desc = '退出 insert 模式' },
  ['<m-h>'] = { rhs = '<left>', desc = '向左移动光标' },
  ['<m-j>'] = { rhs = '<down>', desc = '向下移动光标' },
  ['<m-k>'] = { rhs = '<up>', desc = '向上移动光标' },
  ['<m-l>'] = { rhs = '<right>', desc = '向右移动光标' },
})

-- 定义 normal 模式下的按键映射
create_keymaps('n', {
  ['<leader>rs'] = { rhs = '<cmd>restart<cr>', desc = '重启 Neovim' },
  ['<leader>wj'] = { rhs = '<cmd>split<cr>', desc = '垂直方向生成新窗口' },
  ['<leader>wl'] = { rhs = '<cmd>vertical split<cr>', desc = '水平方向生成新窗口' },
  ['<leader>wd'] = { rhs = '<cmd>close<cr>', desc = '关闭当前窗口' },
  ['<leader>wo'] = { rhs = '<cmd>only<cr>', desc = '关闭除当前窗口外的其他窗口' },
  ['<c-h>'] = { rhs = '<c-w>h', desc = '跳转到左侧窗口' },
  ['<c-j>'] = { rhs = '<c-w>j', desc = '跳转到下方窗口' },
  ['<c-k>'] = { rhs = '<c-w>k', desc = '跳转到上方窗口' },
  ['<c-l>'] = { rhs = '<c-w>l', desc = '跳转到右侧窗口' },
  ['<m-h>'] = { rhs = '<cmd>vertical resize +1<cr>', desc = '窗口宽度 + 1' },
  ['<m-j>'] = { rhs = '<cmd>resize -1<cr>', desc = '窗口高度 - 1' },
  ['<m-k>'] = { rhs = '<cmd>resize +1<cr>', desc = '窗口高度 + 1' },
  ['<m-l>'] = { rhs = '<cmd>vertical resize -1<cr>', desc = '窗口宽度 - 1' },
  ['<leader>ch'] = { rhs = '<cmd>nohlsearch<cr>', desc = '清除搜索高亮' },
  U = { rhs = '<c-r>', desc = '重做/反撤销' },
  ['+'] = { rhs = '<c-a>', desc = '数字 + 1' },
  ['-'] = { rhs = '<c-x>', desc = '数字 - 1' },
  ['<m-z>'] = { rhs = utils.toggle_textwrap, desc = '手动切换文本包裹' },
  ['<leader>cp'] = {
    rhs = function()
      local buf = vim.api.nvim_get_current_buf()
      local name = vim.api.nvim_buf_get_name(buf)
      if vim.bo[buf].buftype ~= '' or name == '' then
        vim.api.nvim_echo({
          { ' keymap ', 'DiagnosticVirtualTextWarn' },
          {  ' 当前缓冲区不是普通文件缓冲区', 'WarningMsg' },
        }, false, {})
      else
        vim.fn.setreg(vim.v.register, name)
        vim.api.nvim_echo({
          { ' keymap ', 'DiagnosticVirtualTextInfo' },
          { ' 已复制当前文件路径: ' },
          { name, 'DiagnosticVirtualLinesInfo' },
        }, false, {})
      end
    end,
    desc = '复制当前文件路径',
  },
})

-- 定义 visual 模式下的按键映射
create_keymaps('x', {
  p = { rhs = '"_xP', desc = '替换选区(不写入寄存器)' },
})

-- 创建考虑文本包裹时的移动映射回调
local wrap_move = function(key)
  return function()
    local win = vim.api.nvim_get_current_win()
    return vim.wo[win].wrap and 'g' .. key or key
  end
end

-- 定义 normal/visual 模式下的按键映射
create_keymaps({ 'n', 'x' }, {
  x = { rhs = '"_x', desc = '删除选区(不写入寄存器)' },
  c = { rhs = '"_c', desc = '修改选区(不写入寄存器)' },
  j = { rhs = wrap_move('j'), expr = true, desc = '向下移动光标(开启文本包裹时, 按屏幕行移动)' },
  k = { rhs = wrap_move('k'), expr = true, desc = '向上移动光标(开启文本包裹时, 按屏幕行移动)' },
})

-- 定义 normal/visual/operator 模式下的按键映射
create_keymaps({ 'n', 'x', 'o' }, {
  H = { rhs = '^', desc = '跳转到行首(第一个非空字符)' },
  L = { rhs = '$', desc = '跳转到行尾' },
})
