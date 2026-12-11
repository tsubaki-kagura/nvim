-- 创建用户自动命令组
local group = vim.api.nvim_create_augroup('user.autocmds', {})

-- 跳过光标恢复的文件类型
local skip_restore_cursor_ft = {
    gitcommit = true,
    gitrebase = true,
}

-- 打开文件时, 将光标恢复至上次退出时的位置
vim.api.nvim_create_autocmd('BufWinEnter', {
    group = group,
    callback = function(event)
        local buf = event.buf
        if vim.b[buf].did_restore_cursor then return end
        local ft = vim.bo[event.buf].filetype
        if skip_restore_cursor_ft[ft] then return end
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] < 1 or mark[1] > lcount then return end
        vim.api.nvim_win_set_cursor(event.win, mark)
        vim.b[buf].did_restore_cursor = true
    end,
})
