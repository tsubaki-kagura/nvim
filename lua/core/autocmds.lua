-- 创建用户自动命令组
local group = vim.api.nvim_create_augroup('user.autocmds', {})

-- 创建自定义自动命令创建函数
local create_autocmd = function(event, opts)
  vim.api.nvim_create_autocmd(event, vim.tbl_extend('force', { group = group }, opts))
end

-- 跳过光标恢复的文件类型
local skip_restore_cursor_ft = {
  gitcommit = true,
  gitrebase = true,
}

-- 展示文件内容时, 将光标恢复至上次退出时的位置
create_autocmd('BufWinEnter', {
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

-- 需要开启文本包裹的文件类型
local textwrap_ft = {
  gitcommit = true,
  gitrebase = true,
  markdown = true,
  text = true,
}

-- 展示文件内容时, 开启文本包裹
create_autocmd('BufWinEnter', {
  callback = function(event)
    local win, ft = event.win, vim.bo[event.buf].filetype
    vim.wo[win].wrap = textwrap_ft[ft] or false
  end,
})

-- 仅在 UI 就绪后, 联通系统剪贴板
create_autocmd('UIEnter', {
  callback = function()
    vim.o.clipboard = 'unnamedplus'
  end,
})

-- 复制/粘贴选区后, 短暂高亮选区
create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  callback = function()
    vim.hl.hl_op({ higroup = 'Visual', timeout = vim.o.updatetime })
  end,
})

-- 进入/离开 insert 模式后, 开启/关闭"垂直标尺"
create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
  callback = function(event)
    local win = event.win
    if not vim.w[win].saved_colorcolumn and vim.wo[win].colorcolumn then
      vim.w[win].saved_colorcolumn = vim.wo[win].colorcolumn
    end
    if event.event == 'InsertEnter' then
      vim.wo[win].colorcolumn = ''
    elseif event.event == 'InsertLeave' then
      vim.wo[win].colorcolumn = vim.w[win].saved_colorcolumn
    end
  end,
})
