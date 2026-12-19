local move = require('mini.move')

-- 配置 mini.move 插件
move.setup({
  mappings = {
    left = '<m-h>',
    right = '<m-l>',
    down = '<m-j>',
    up = '<m-k>',
    line_left = '<m-h>',
    line_right = '<m-l>',
    line_down = '<m-j>',
    line_up = '<m-k>',
  },
  options = { reindent_linewise = true },
})
