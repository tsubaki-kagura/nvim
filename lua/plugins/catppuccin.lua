require('catppuccin').setup({
  flavour = 'mocha',
  term_colors = true,
  styles = { conditionals = {} }, -- 去除条件语句斜体
  highlight_overrides = {
    mocha = function(colors)
      return {
        CursorLine = { link = 'ColorColumn' },
        Visual = { style = {} }, -- 去除 Visual 粗体
        WinSeparator = { fg = colors.subtext0 },
        MsgArea = { bg = colors.mantle },
        BlinkIndent = { fg = colors.surface1 },
        BlinkIndentLavender = { fg = colors.lavender },
      }
    end,
  },
  auto_integrations = false,
  integrations = {
    lualine = { -- 配置 lualine 主题
      mocha = function(colors)
        local theme = function(mode_color)
          for mode, color in pairs(mode_color) do
            mode_color[mode] = {
              a = { bg = color, fg = colors.mantle, gui = 'bold' },
              b = { bg = colors.surface1, fg = colors.text },
              c = { bg = colors.base, fg = colors.text },
            }
          end
          return mode_color
        end
        return theme({
          normal = colors.lavender,
          insert = colors.blue,
          command = colors.mauve,
          visual = colors.sky,
          terminal = colors.pink,
          replace = colors.red,
          inactive = colors.surface1,
        })
      end,
    },
  },
})

-- 应用 catppuccin 主题
vim.cmd.colorscheme('catppuccin-nvim')
