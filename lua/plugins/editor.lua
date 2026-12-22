local move = require('mini.move')

-- 配置 mini.move 插件
move.setup({
  mappings = {
    left = '<m-h>',
    right = '<m-l>',
    down = '<m-j>',
    up = '<m-k>',
    line_left = '<c-m-h>',
    line_right = '<c-m-l>',
    line_down = '<c-m-j>',
    line_up = '<c-m-k>',
  },
  options = { reindent_linewise = true },
})
