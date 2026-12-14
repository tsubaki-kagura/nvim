-- 必需依赖检测
local dependencies = { 'tree-sitter', vim.fn.has('win64') == 1 and 'cl' or 'cc' }
for _, dependency in pairs(dependencies) do
  if vim.fn.executable(dependency) == 0 then
    return vim.api.nvim_echo({
      { ' nvim-treesitter/dependency ', 'DiagnosticVirtualTextWarn' },
      { ' 缺失必需依赖 ' },
      { dependency .. ' ', 'WarningMsg' },
    }, true, {})
  end
end

local utils = require('utils')
local treesitter = require('nvim-treesitter')

-- 不需要开启 treesitter 的文件类型
local ignore_ft = {
  pager = true,
  minifiles = true,
  ['minifiles-help'] = true,
  buffer_manager = true,
  ['nvim-pack'] = true,
}

-- 启用 treesitter 支持
local enable_treesitter_support = function(win, buf, lang)
  vim.treesitter.start(buf, lang)
  if vim.treesitter.query.get(lang, 'folds') then
    vim.wo[win][0].foldmethod = 'expr'
    vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
    vim.wo[win][0].foldlevel = 99
  end
  if vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = treesitter.indentexpr
  end
end

-- 根据文件类型自动启用对应的 treesitter 支持
utils.create_autocmd('FileType', {
  callback = function(event)
    local win, buf = event.win, event.buf
    if ignore_ft[event.match] then return end
    local lang = vim.treesitter.language.get_lang(event.match)
    if vim.list_contains(treesitter.get_installed(), lang) then
      enable_treesitter_support(win, buf, lang)
    elseif vim.list_contains(treesitter.get_available(), lang) then
      treesitter.install({ lang }, { summary = true })
        :await(function(err, ok)
          if not err and ok then
            return enable_treesitter_support(win, buf, lang)
          end
          vim.api.nvim_echo({{ vim.inspect(err), 'ErrorMsg' }}, true, {})
        end)
    end
  end,
})
