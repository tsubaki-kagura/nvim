local bm = require('buffer_manager')
local bmui = require('buffer_manager.ui')
local utils = require('utils')
local popup = require('plenary.popup')
local files = require('mini.files')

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

-- buffer manager 相关映射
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

-- 维护隐藏文件的显示状态
local hide_dotfiles = true
local hidden_filter = function(entry)
  return not (hide_dotfiles and vim.startswith(entry.name, '.'))
end

-- 配置 mini.files 插件
files.setup({
  content = { filter = hidden_filter }, -- 默认不显示隐藏文件
  mappings = {
    close = 'q',
    go_in_plus = 'l',
    go_out_plus = 'h',
    mark_goto = '\'',
    mark_set = 'm', -- 注意这里标记的是当前条目所在的目录
    show_help = 'g?',
    synchronize = '=',
  },
  options = { lsp_timeout = vim.o.updatetime },
  windows = {
    width_focus = 32,
    width_nofocus = 24,
  },
})

-- mini.files 相关映射
utils.create_keymaps('n', {
  ['<leader>me'] = {
    rhs = function()
      if files.close() then return end
      local buf = vim.api.nvim_get_current_buf()
      if vim.bo[buf].buftype ~= '' then return end -- 非普通文件缓冲区一律不许打开文件管理器
      local cwd, file = vim.fn.getcwd(), vim.api.nvim_buf_get_name(buf)
      if file == '' then -- 在新创建的文件内, 基于当前目录打开文件管理器
        return files.open(cwd, false)
      end
      local branch, relpath = { cwd }, vim.fs.relpath(cwd, file)
      for _, part in ipairs(vim.split(relpath, '/')) do
        branch[#branch + 1] = vim.fs.joinpath(branch[#branch], part)
      end
      files.open(cwd, false)
      files.set_branch(branch) -- 基于生成的 branch 定位到当前文件
      files.trim_right() -- 去掉预览窗口
    end,
    desc = '打开文件管理器',
  }
})

-- 封装在新的窗口中打开文件的逻辑
local open_file_in_new_window = function(buf, action)
  return function()
    local chunk = {{ ' mini.files ', 'DiagnosticVirtualTextWarn' }}
    local entry = files.get_fs_entry(buf)
    if entry == nil then
      vim.api.nvim_echo(vim.list_extend(chunk, {
        { ' 无法打开 ' },
        { '未保存', 'WarningMsg' },
        { ' 的条目 ' },
      }), false, {})
    elseif entry.fs_type == 'directory' then
      vim.api.nvim_echo(vim.list_extend(chunk, {
        { ' 仅接受 ' },
        { '文件', 'WarningMsg' },
        { ' 作为操作对象 ' },
      }), false, {})
    elseif entry.fs_type == 'file' then
      local state = files.get_explorer_state()
      local cur_win, target_win = state.target_window, nil
      vim.api.nvim_win_call(cur_win, function()
        vim.cmd(action)
        target_win = vim.api.nvim_get_current_win()
      end)
      if target_win then
        files.set_target_window(target_win)
        files.go_in({ close_on_file = true })
      end
    end
  end
end

-- 打开文件管理器后, 动态注册新的按键映射
utils.create_autocmd('User', {
  pattern = 'MiniFilesBufferCreate',
  callback = function(event)
    local buf = event.data.buf_id
    utils.create_keymaps('n', {
      ['<m-h>'] = {
        rhs = function()
          hide_dotfiles = not hide_dotfiles
          files.refresh({
            content = { filter = hidden_filter },
          })
        end,
        desc = 'Toggle hidden',
        buf = buf,
      },
      ['<m-l>'] = {
        rhs = open_file_in_new_window(buf, 'vertical split'),
        desc = 'Go to entry plus(vsplit)',
        buf = buf,
      },
      ['<m-j>'] = {
        rhs = open_file_in_new_window(buf, 'split'),
        desc = 'Go to entry plus(split)',
        buf = buf,
      },
    })
  end,
})
