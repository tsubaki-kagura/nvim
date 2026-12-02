local mini_icons = require('mini.icons')
local lualine = require('lualine')
local utils = require('utils')

local git_branch = require('lualine.components.branch.git_branch')
local mocha_colors = require('catppuccin.palettes').get_palette('mocha')

vim.o.showmode = false
vim.o.showtabline = 0

mini_icons.setup({ style = 'glyph' })
mini_icons.mock_nvim_web_devicons()

local register = ''
utils.create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  callback = vim.schedule_wrap(function(event)
    if event.event == 'RecordingEnter' and register == '' then
      register = vim.fn.reg_recording()
      lualine.refresh()
    elseif event.event == 'RecordingLeave' and register ~= '' then
      register = ''
      lualine.refresh()
    end
  end),
})

local pending_key = ''
vim.on_key(function(_, typed)
  if typed == '' then return end
  vim.schedule(function() -- 捕获触发 operator-pending 模式的按键
    if vim.api.nvim_get_mode().mode == 'no' then
      pending_key = pending_key .. typed
      lualine.refresh()
    end
  end)
  local mode = vim.api.nvim_get_mode()
  if mode.mode == 'no' then -- 捕获触发 operator-pending 模式后继续按下的按键
    pending_key = pending_key .. typed
    lualine.refresh({ force = true })
  elseif pending_key ~= '' then -- 录制结束后需要清空 pending_key
    pending_key = ''
  end
end)

utils.create_autocmd('MarkSet', {
  callback = vim.schedule_wrap(function(event)
    local line, name = event.data.line, event.data.name
    local chunk = {{ ' mark ', 'DiagnosticVirtualTextInfo' }}
    if line == 0 then
      vim.api.nvim_echo({
        { ' mark ', 'DiagnosticVirtualTextInfo' },
        { (' %s '):format(name), 'DiagnosticOk' },
        { 'is no longer set' },
      }, false, {})
    else
      local text = vim.api.nvim_buf_get_lines(event.buf, line - 1, line, false)[1] or ''
      local col = vim.fn.charidx(text, event.data.col) + 1
      vim.api.nvim_echo({
        { ' mark ', 'DiagnosticVirtualTextInfo' },
        { (' %s '):format(name), 'DiagnosticOk' },
        { ('set at line %d, column %d'):format(line, col) },
      }, false, {})
    end
  end),
})

local find_git_dir = git_branch.find_git_dir
git_branch.find_git_dir = function(dir_path)
  if not dir_path then
    local name = vim.api.nvim_buf_get_name(0)
    if name == '' or (name:match('^%a[%w+.-]*://') ~= nil and not name:match('^term://')) then
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        local file = vim.api.nvim_buf_get_name(buf)
        if vim.bo[buf].buftype == '' and file ~= '' and not file:match('://') then
          dir_path = vim.fn.fnamemodify(file, ':p:h')
          break
        end
      end
    end
  end
  return find_git_dir(dir_path)
end

local common_component_separator = { left = '', right = '' }
local common_components = {
  filetype = {
    'filetype',
    separator = { right = '' },
    fmt = function(str)
      return str ~= '' and str or 'file'
    end,
  },
  encoding = {
    'encoding',
    icon = '',
    color = { fg = mocha_colors.teal },
    padding = { left = 1, right = 0 },
    fmt = function(str)
      return str:upper()
    end,
  },
  filename = {
    'filename',
    path = 1,
    shorting_target = 64,
    symbols = {
      modified = '󰷬',
      readonly = '󰷧',
      unnamed = '󰄰',
      newfile = '',
    },
  },
  filesize = {
    'filesize',
    icon = '',
    color = { bg = mocha_colors.surface1 },
    separator = common_component_separator,
  },
  fileformat = {
    'fileformat',
    icon = '󰘤',
    color = { fg = mocha_colors.teal },
    symbols = {
      unix = 'LF',
      dos = 'CRLF',
      mac = 'CR',
    },
  },
  progress = {
    'progress',
    separator = { left = '' },
    icon = '',
  },
}

local exception_components = {
  filetype = vim.tbl_extend(
    'force', common_components.filetype,
    { separator = common_component_separator }
  ),
  progress = vim.tbl_extend(
    'force', common_components.progress,
    { separator = common_component_separator }
  ),
}

local ignore_ft = vim.tbl_keys(vim.tbl_extend('force', utils.ui2_ft, utils.plugin_ft))

lualine.setup({
  options = {
    theme = 'catppuccin-nvim',
    component_separators = { left = '' },
    ignore_focus = ignore_ft,
  },
  sections = { -- 聚焦时的状态栏组件
    lualine_a = {
      {
        'mode',
        separator = { left = '' },
        fmt = function(str)
          local point = str:sub(2, 2) == '-' and 3 or 1
          return str:sub(1, point) .. str:sub(point + 1):lower()
        end,
      },
    },
    lualine_b = { common_components.filetype },
    lualine_c = { common_components.encoding, common_components.filename },
    lualine_x = {
      {
        function()
          return pending_key
        end,
        cond = function()
          return pending_key ~= ''
        end,
        fmt = function(str)
          return str ~= nil and pending_key or ''
        end,
        icon = '',
        color = { fg = mocha_colors.teal },
      },
      {
        function()
          return register
        end,
        cond = function()
          return register ~= ''
        end,
        fmt = function(str)
          return str ~= nil and register or ''
        end,
        icon = '',
        color = { fg = mocha_colors.red },
      },
      {
        'searchcount',
        icon = '󰱼',
        color = { fg = mocha_colors.rosewater },
        timeout = 250,
      },
      {
        'branch',
        icon = '',
        color = { fg = mocha_colors.pink },
      },
      common_components.filesize,
      common_components.fileformat,
    },
    lualine_y = { common_components.progress },
    lualine_z = {
      {
        'location',
        separator = { right = '' },
      },
    },
  },
  inactive_sections = { -- 离焦时的状态栏组件
    lualine_b = { exception_components.filetype },
    lualine_c = { common_components.encoding, common_components.filename },
    lualine_x = { common_components.filesize, common_components.fileformat },
    lualine_y = { exception_components.progress },
  },
})
