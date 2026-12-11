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

vim.keymap.set('n', '<leader>rs', '<cmd>restart<cr>', { silent = true, desc = '重启 Neovim' })
