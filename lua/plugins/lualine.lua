local icons = require('mini.icons')
local lualine = require('lualine')
local colors = require('catppuccin.palettes').get_palette('mocha')
local utils = require('utils')

-- 关闭模式显示
vim.o.showmode = false

-- 配置 mini.icons 插件
icons.setup({ style = 'glyph' })
icons.mock_nvim_web_devicons() -- 模拟 nvim-web-devicons 插件调用

-- 抽取公共组件
local common_components = {
  filetype = {
    'filetype',
    separator = { right = '' },
    fmt = function(text)
      return text == '' and 'unknown' or text
    end,
  },
  encoding = {
    'encoding',
    icon = '',
    color = { fg = colors.teal },
    padding = { left = 1 },
    fmt = function(text)
      return text:upper()
    end,
  },
  filename = {
    'filename',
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
    color = { bg = colors.surface1 },
    separator = { left = '', right = '' },
  },
  fileformat = {
    'fileformat',
    icon = '󰘤',
    color = { fg = colors.teal },
    symbols = {
      unix = 'LF',
      dos = 'CRLF',
      mac = 'CR',
    },
  },
  progress = {
    'progress',
    icon = '',
    separator = { left = '' },
  },
}

-- 维护自定义 register 组件的内部状态
local register = ''
utils.create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  callback = function(event)
    if event.event == 'RecordingEnter' and register == '' then
      register = vim.fn.reg_recording()
    elseif event.event == 'RecordingLeave' and register ~= '' then
      register = ''
    end
    vim.schedule(lualine.refresh)
  end,
})

-- 不需要忽略的特殊窗口的缓冲区类型
local not_ignore_bt = {
  quickfix = true,
  help = true,
}

-- 配置 lualine 插件
lualine.setup({
  options = {
    theme = 'catppuccin-nvim',
    component_separators = { left = '' },
    ignore_focus = function(win)
      local bt = vim.bo[vim.api.nvim_win_get_buf(win)].buftype
      return not not_ignore_bt[bt] and bt ~= ''
    end,
  },
  sections = { -- 聚焦时的状态栏
    lualine_a = {
      {
        'mode',
        separator = { left = '' },
        fmt = function(text)
          local mid = text:sub(2, 2) == '-' and 3 or 1
          return text:sub(1, mid) .. text:sub(mid + 1):lower()
        end,
      },
    },
    lualine_b = { common_components.filetype },
    lualine_c = { common_components.encoding, common_components.filename },
    lualine_x = {
      {
        function()
          return register
        end,
        cond = function()
          return register ~= ''
        end,
        icon = '',
        color = { fg = colors.red },
        fmt = function(text)
          return text ~= nil and register or ''
        end,
      },
      {
        'searchcount',
        icon = '󰱼',
        color = { fg = colors.rosewater },
        timeout = vim.o.updatetime,
        padding = { left = 1 },
      },
      {
        'branch',
        icon = '',
        color = { fg = colors.pink },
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
  inactive_sections = { -- 离焦时的状态栏
    lualine_b = {
      vim.tbl_deep_extend('force', common_components.filetype, {
        separator = { left = '' },
      }),
    },
    lualine_c = { common_components.encoding, common_components.filename },
    lualine_x = { common_components.filesize, common_components.fileformat },
    lualine_y = {
      vim.tbl_deep_extend('force', common_components.progress, {
        separator = { right = '' },
      }),
    },
  },
})
