-- 必需依赖检测
local dependencies = { 'tree-sitter', vim.fn.has('win64') == 1 and 'cl' or 'cc' }
for _, dependency in pairs(dependencies) do
  if vim.fn.executable(dependency) == 0 then
    return vim.api.nvim_echo({
      { ' nvim-treesitter ', 'DiagnosticVirtualTextWarn' },
      { (' 缺失必需依赖 %s'):format(dependency), 'WarningMsg' },
    }, true, {})
  end
end

local utils = require('utils')
local treesitter = require('nvim-treesitter')
local ts_ctx = require('treesitter-context')

-- 启用 treesitter 支持
local enable_treesitter_support = function(win, buf, lang)
  vim.treesitter.start(buf, lang)
  if vim.treesitter.query.get(lang, 'folds') then
    vim.wo[win][0].foldmethod = 'expr'
    utils.set_foldexpr(win, buf, vim.treesitter.foldexpr)
    vim.wo[win][0].foldlevel = 99
  end
  if vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = treesitter.indentexpr
  end
  vim.b[buf].did_enable_treesitter = true
end

-- 根据缓冲区类型和文件类型判断是否需要忽略 treesitter 支持
local is_ignore = function(buf)
  local bt, ft = vim.bo[buf].buftype, vim.bo[buf].filetype
  if bt == '' and ft == 'directory' then
    return true
  elseif bt == 'help' and ft == 'help' then
    return false
  else
    return bt ~= '' or ft == ''
  end
end

-- 根据文件类型自动启用对应的 treesitter 支持
utils.create_autocmd('BufWinEnter', {
  callback = function(event)
    local win, buf = event.win, event.buf
    if vim.b[buf].did_enable_treesitter or is_ignore(buf) then return end
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if vim.list_contains(treesitter.get_installed(), lang) then
      enable_treesitter_support(win, buf, lang)
    elseif vim.list_contains(treesitter.get_available(), lang) then
      treesitter.install({ lang }, { summary = true })
        :await(function(err, ok)
          if not err and ok then
            enable_treesitter_support(win, buf, lang)
          else
            vim.api.nvim_echo({
              { ' nvim-treesitter ', 'DiagnosticVirtualTextError' },
              { (' %s'):format(vim.inspect(err)), 'ErrorMsg' }
            }, true, {})
          end
      end)
    else
      vim.api.nvim_echo({
        { ' nvim-treesitter ', 'DiagnosticVirtualTextWarn' },
        { (' %s 暂未被支持'):format(lang), 'WarningMsg' },
      }, true, {})
    end
  end,
})

-- 配置 nvim-treesitter-context 插件
ts_ctx.setup({
  on_attach = function(buf)
    return vim.bo[buf].buftype == '' and vim.bo[buf].filetype ~= ''
  end,
})
