require('catppuccin').setup({
  flavour = 'mocha',
  term_colors = true,
  styles = { conditionals = {} }, -- 去除条件语句斜体
  custom_highlights = function(colors)
    return {
      CursorLine = { link = 'ColorColumn' },
      Visual = { style = {} }, -- 去除 Visual 粗体
      WinSeparator = { fg = colors.subtext0 },
    }
  end,
})

-- 应用 catppuccin 主题
vim.cmd.colorscheme('catppuccin-nvim')
