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
    local buf, ft = event.buf, vim.bo[event.buf].filetype
    if vim.b[buf].did_restore_cursor or skip_restore_cursor_ft[ft] then return end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] < 1 or mark[1] > lcount then return end
    vim.api.nvim_win_set_cursor(event.win, mark)
    vim.b[buf].did_restore_cursor = true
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

-- 需要开启文本包裹的文件类型
local textwrap_ft = {
  gitcommit = true,
  gitrebase = true,
  markdown = true,
  text = true,
}

-- 文本包裹开启与否的相关配置
local textwrap_config = {
  [true] = {
    wrap = true,
    linebreak = true,
    colorcolumn = '',
  },
  [false] = {
    wrap = false,
    linebreak = false,
  },
}

-- 展示文件内容时, 根据文件类型开启/关闭文本包裹
create_autocmd('BufWinEnter', {
  callback = function(event)
    local wo, bo = vim.wo[event.win][0], vim.bo[event.buf]
    local is_textwrap = textwrap_ft[bo.filetype] or false
    for key, value in pairs(textwrap_config[is_textwrap]) do
      wo[key] = value
    end
    if not is_textwrap then -- 仅在代码模式中保存 saved_colorcolumn 变量
      vim.b[event.buf].saved_colorcolumn = wo.colorcolumn
    end
  end,
})

-- 仅在代码模式中进入/离开 insert 模式后, 开启/关闭"垂直标尺"
create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
  callback = function(event)
    if not textwrap_ft[vim.bo[event.buf].filetype] then
      local wo = vim.wo[event.win][0]
      if event.event == 'InsertEnter' then
        wo.colorcolumn = ''
      elseif event.event == 'InsertLeave' then
        wo.colorcolumn = vim.b[event.buf].saved_colorcolumn
      end
    end
  end,
})
