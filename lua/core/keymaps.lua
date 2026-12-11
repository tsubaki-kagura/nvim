-- 定义 <leader> 和 <localleader> 为 <space>
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- 定义常用按键映射
vim.keymap.set('i', 'jk', '<esc>', { silent = true, desc = '退出 insert 模式' })
vim.keymap.set('n', '<leader>rs', '<cmd>restart<cr>', { silent = true, desc = '重启 Neovim' })
