local treesitter = require('nvim-treesitter')
local utils = require('utils')

local disable_treesitter_ft = vim.tbl_extend('force', utils.ui2_ft, utils.plugin_ft)

local enable_treesitter = function(buf, lang)
  vim.treesitter.start(buf, lang)
  vim.bo[buf].indentexpr = 'v:lua.require("nvim-treesitter").indentexpr()'
end

utils.create_autocmd('FileType', {
  callback = function(event)
    if not disable_treesitter_ft[event.match] then
      local lang = vim.treesitter.language.get_lang(event.match)
      if vim.list_contains(treesitter.get_installed(), lang) then
        enable_treesitter(event.buf, lang)
      elseif vim.list_contains(treesitter.get_available(), lang) then
        treesitter.install({ lang }, { summary = true }):await(function(err, ok)
          if not err and ok then
            enable_treesitter(event.buf, lang)
          else
            vim.api.nvim_echo({{ vim.inspect(err), 'ErrorMsg' }}, true, {})
          end
        end)
      end
    end
  end,
})
