-- 定义 <leader> 和 <localleader> 为 <space>
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- 创建自定义按键映射创建函数
local create_keymaps = function(mode, keymaps)
    for lhs, keymap in pairs(keymaps) do
        local rhs = '<nop>'
        rhs, keymap.rhs = keymap.rhs, nil
        local opts = vim.tbl_extend('force', { silent = true }, keymap)
        vim.keymap.set(mode, lhs, rhs, opts)
    end
end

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
})

-- 定义 visual 模式下的按键映射
create_keymaps('x', {
    p = { rhs = '"_xP', desc = '替换选区(不写入寄存器)' },
    ['<m-h>'] = { rhs = '<gv', desc = '左缩进选区' },
    ['<m-j>'] = { rhs = ':m \'>+1<cr>gv=gv', desc = '下移选区' },
    ['<m-k>'] = { rhs = ':m \'<-2<cr>gv=gv', desc = '上移选区' },
    ['<m-l>'] = { rhs = '>gv', desc = '右缩进选区' },
})
