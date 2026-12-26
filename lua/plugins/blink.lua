local indent = require('blink.indent')
local pairs = require('blink.pairs')
-- local cmp = require('blink.cmp')

-- 配置 blink.indent 插件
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

-- 依赖下载失败的处理器
local error_handler = function(component)
  return function(err)
    vim.api.nvim_echo({
      { (' blink.%s '):format(component), 'DiagnosticVirtualTextError' },
      { (' %s'):format(vim.inspect(err)), 'ErrorMsg' },
    }, true, {})
  end
end

-- 配置 blink.pairs 插件
pairs.download():timeout(10000)
  :on_reject(error_handler('pairs'))
  :on_resolve(function()
    pairs.setup({
      mappings = {
        wrap = { -- 配对符移动快捷键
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
  end)

-- 配置 blink.cmp 插件
-- cmp.download():timeout(10000)
--   :on_reject(error_handler('cmp'))
--   :on_resolve(function()
--     cmp.setup()
--   end)
