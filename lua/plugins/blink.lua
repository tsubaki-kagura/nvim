local indent = require('blink.indent')
local pairs = require('blink.pairs')

indent.setup({
  mappings = {
    object_scope = 'ii', -- 特殊文本对象, 表示当前缩进内的所有行
    object_scope_with_border = 'ai', -- 类似于 ii, 但额外包括缩进的头和尾
    goto_top = '[i',
    goto_bottom = ']i',
  },
  static = {
    char = '│',
    highlights = { 'BlinkIndent' },
  },
  scope = {
    char = '│',
    indent_at_cursor = true,
    highlights = { 'BlinkIndentLavender' },
  },
})

pairs.download():timeout(10000)
  :on_resolve(vim.schedule_wrap(function()
    pairs.setup({
      mappings = {
        wrap = {
          ['<c-f>'] = 'motion',
          ['<c-b>'] = 'motion_reverse',
          ['<c-s-b>'] = false,
        },
      },
      highlights = {
        groups = {
          'BlinkPairsText',
          'BlinkPairsLavender',
          'BlinkPairsBlue',
          'BlinkPairsSapphire',
          'BlinkPairsSky',
          'BlinkPairsTeal',
          'BlinkPairsGreen',
        },
        unmatched_group = 'BlinkPairsUnmatched',
        matchparen = {
          include_surrounding = true,
          group = 'BlinkPairsMatchParen',
        },
      },
    })
  end))
  :on_reject(vim.schedule_wrap(function(err)
    vim.api.nvim_echo({{ vim.inspect(err), 'ErrorMsg' }}, true, {})
  end))
