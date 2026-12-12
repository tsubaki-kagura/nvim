local ui2 = require('vim._core.ui2')
local cmdline = require('tiny-cmdline')

-- 配置默认命令行高度
vim.o.cmdheight = 0

-- 配置内置 ui2 功能
ui2.enable({
  msg = {
    targets = { default = 'msg' },
  },
})

-- 配置 cmdline 插件
cmdline.setup({
  position = { y = '25%' },
  title = {
    enabled = true,
    pos = 'left',
    formats = {
      { type = ':', pattern = '^%s*lua%s+', title = ' Lua ' },
      { type = ':', pattern = '^%s*!', title = ' Shell ' },
      { type = ':', pattern = '^%s*he?l?p?%s+', title = ' Help ' },
      { type = ':', pattern = '^%s*=', title = ' Expression ' },
      { title = ' CmdLine ' },
    },
  },
})
