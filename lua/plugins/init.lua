-- 关闭远程插件支持
vim.g.loaded_remote_plugins = 1

-- 关闭非必要的插件提供商
for _, provider in pairs({ 'node', 'perl', 'python3', 'ruby' }) do
  vim.g[('loaded_%s_provider'):format(provider)] = 0
end

-- 关闭内置配对符高亮支持
vim.g.loaded_matchparen = 1

-- 生成插件完整地址
local gh = function(repo)
  return ('https://github.com/%s.git'):format(repo)
end

-- 安装插件
vim.pack.add({
  {
    src = gh('catppuccin/nvim'),
    name = 'catppuccin',
  },
  gh('nvim-mini/mini.icons'),
  gh('nvim-lualine/lualine.nvim'),
  gh('rachartier/tiny-cmdline.nvim'),
  gh('saghen/blink.lib'),
  gh('saghen/blink.indent'),
  {
    src = gh('saghen/blink.pairs'),
    version = vim.version.range('*'),
  },
  gh('saghen/blink.cmp'),
  gh('tsubaki-kagura/plenary.nvim'),
  gh('j-morano/buffer_manager.nvim'),
  gh('nvim-mini/mini.files'),
  gh('nvim-treesitter/nvim-treesitter'),
  gh('nvim-treesitter/nvim-treesitter-context'),
  gh('tsubaki-kagura/mason.nvim'),
  gh('nvim-mini/mini.move'),
})

-- 导入插件配置
require('plugins.catppuccin')
require('plugins.lualine')
require('plugins.cmdline')
require('plugins.blink')
require('plugins.explorer')
require('plugins.treesitter')
require('plugins.mason')
require('plugins.lsp')
require('plugins.editor')
