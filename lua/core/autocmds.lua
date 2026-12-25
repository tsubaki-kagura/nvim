local utils = require('utils')

-- 自定义自动命令创建函数
local create_autocmd = utils.create_autocmd

-- 跳过光标恢复的文件类型
local skip_restore_cursor_ft = {
  gitcommit = true,
  gitrebase = true,
}

-- 展示文件内容时, 将光标恢复至上次退出时的位置
create_autocmd('BufWinEnter', {
  callback = function(event)
    local buf, win = event.buf, event.win
    if vim.b[buf].did_restore_cursor then return end
    local bt, ft = vim.bo[buf].buftype, vim.bo[buf].filetype
    if bt ~= '' or skip_restore_cursor_ft[ft] or ft == '' then return end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] < 1 or mark[1] > lcount then return end
    vim.api.nvim_win_set_cursor(win, mark)
    vim.b[buf].did_restore_cursor = true
  end,
})

-- 展示文件内容时, 根据文件类型开启/关闭文本包裹
create_autocmd('BufWinEnter', {
  callback = function(event)
    utils.auto_toggle_textwrap(event.win, event.buf)
  end,
})

-- 进入/离开 insert 模式后, 开启/关闭"垂直标尺"
create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
  callback = function(event)
    utils.auto_toggle_colorcolumn(event.win, event.buf, event.event)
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

-- 创建/删除 mark 时, 发出提示消息
create_autocmd('MarkSet', {
  callback = function(event)
    local chunk, line = {
      { ' mark.set ', 'DiagnosticVirtualTextInfo' },
      { (' %s '):format(event.data.name), 'WarningMsg' },
    }, event.data.line
    if line == 0 then
      table.insert(chunk, { 'removed' })
    else
      local lines = vim.api.nvim_buf_get_lines(event.buf, math.floor(line - 1), line, true)
      local col = vim.fn.charidx(lines[1] or '', event.data.col) + 1
      table.insert(chunk, { ('created at (%d, %d)'):format(line, col) })
    end
    vim.api.nvim_echo(chunk, false, {})
  end,
})
