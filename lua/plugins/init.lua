vim.g.loaded_remote_plugins = 1
vim.g.loaded_matchparen = 1
vim.g.loaded_netrw = 1

local providers = { 'node', 'perl', 'python3', 'ruby' }
for _, provider in pairs(providers) do
  vim.g[('loaded_%s_provider'):format(provider)] = 0
end

local gh = function(repo)
  return ('https://github.com/%s.git'):format(repo)
end

vim.pack.add({
  {
    src = gh('catppuccin/nvim'),
    name = 'catppuccin',
  },
  gh('rachartier/tiny-cmdline.nvim'),
  gh('nvim-mini/mini.icons'),
  gh('nvim-lualine/lualine.nvim'),
  gh('saghen/blink.indent'),
  gh('tsubaki-kagura/blink.lib'),
  {
    src = gh('saghen/blink.pairs'),
    version = vim.version.range('*'),
  },
  gh('nvim-mini/mini.files'),
  gh('nvim-lua/plenary.nvim'),
  gh('j-morano/buffer_manager.nvim'),
  gh('nvim-treesitter/nvim-treesitter'),
  gh('ibhagwan/fzf-lua'),
})

require('plugins.catppuccin')
require('plugins.cmdline')
require('plugins.lualine')
require('plugins.blink')
require('plugins.explorer')
require('plugins.treesitter')
require('plugins.fzf')
