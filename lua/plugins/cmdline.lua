local ui2 = require('vim._core.ui2')
local cmdline = require('tiny-cmdline')

-- 配置默认命令行高度
vim.o.cmdheight = 0

-- 配置内置 ui2 功能
ui2.enable({
  msg = {
    targets = {
      default = 'msg',
      list_cmd = 'pager',
      shell_cmd = 'pager',
      shell_err = 'pager',
      shell_out = 'pager',
      shell_ret = 'pager',
      lua_print = 'pager',
      lua_error = 'pager',
      confirm = 'cmd', -- 配置 confirm 消息经 cmd 到达 dialog 窗口
    },
  },
})

-- 为 msg/pager/dialog 窗口添加边框/标题, 并调整其位置
local nvim_win_set_config = vim.api.nvim_win_set_config
vim.api.nvim_win_set_config = function(win, config)
  if win == ui2.wins.msg then
    config = vim.tbl_extend('force', config, {
      title = ' Message ',
      title_pos = 'left',
    })
  elseif win == ui2.wins.pager and config.row then
    config = vim.tbl_extend('force', config, {
      border = vim.o.winborder,
      row = config.row - 1,
      title = ' Pager ',
      title_pos = 'center',
    })
  elseif win == ui2.wins.dialog and config.row then
    config = vim.tbl_extend('force', config, {
      border = vim.o.winborder,
      row = config.row - 1,
      title = ' Dialog ',
      title_pos = 'center',
    })
  end
  return nvim_win_set_config(win, config)
end

-- 配置 cmdline 插件
cmdline.setup({
  position = { y = '25%' },
  native_types = {}, -- 接管 / 和 ? 的输入
  native_dialogs = false, -- 接管 dialog 的输入
  title = {
    enabled = true,
    pos = 'left',
    formats = {
      { type = ':', pattern = '^%s*lua%s+', title = ' Lua ' },
      { type = ':', pattern = '^%s*!', title = ' Shell ' },
      { type = ':', pattern = '^%s*he?l?p?%s+', title = ' Help ' },
      { type = ':', pattern = '^%s*=', title = ' Expression ' },
      { type = '/', title = ' Search ' },
      { type = '?', title = ' Search ' },
      { title = ' CmdLine ' },
    },
  },
})
