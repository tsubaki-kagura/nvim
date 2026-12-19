local utils = require('utils')

-- 配置符号列常驻
vim.o.signcolumn = 'yes'

-- 配置 lsp 通用基础功能
utils.create_autocmd('LspAttach', {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end
  end,
})

-- lsp 加载图标
local spinner = { '⣯', '⣟', '⡿', '⢿', '⣻', '⣽', '⣾', '⣷' }

-- 获取 lsp 加载图标
local spinner_idx = 0
local get_spinner = function()
  spinner_idx = spinner_idx % 8 + 1
  return spinner[spinner_idx]
end

-- 配置 lsp 加载进度
utils.create_autocmd('LspProgress', {
  callback = function(event)
    local value, progress = event.data.params.value, event.data.params.value.percentage
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then return end
    vim.api.nvim_echo({
      { (' %s '):format(client.name), 'DiagnosticVirtualTextInfo' },
      { progress and (' %d%%'):format(progress) or '', 'DiagnosticFloatingWarn' },
      { '', 'DiagnosticFloatingWarn' },
      { (' %s '):format(value.message) },
    }, false, {
      title = (' %s %s'):format(value.kind ~= 'end' and get_spinner() or '✓', 'LSP'),
      id = ('%s-%d'):format(client.name, event.data.params.token),
      kind = 'progress',
      source = ('vim.lsp(%s)'):format(client.name),
      status = value.kind ~= 'end' and 'running' or 'success',
    })
  end,
})

-- 配置诊断文本显示样式
vim.diagnostic.config({
  float = {
    header = '',
    scope = 'cursor',
    format = function(diagnostic)
      local end_str, message = '. ', diagnostic.message
      return vim.endswith(message, end_str) and message or message .. end_str
    end,
    suffix = function(diagnostic)
      local code = diagnostic.code
      return code and ('[%s]'):format(code) or '', 'DiagnosticVirtualTextSuffix'
    end,
  },
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, focus = false })
    end,
  },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '',
      [vim.diagnostic.severity.WARN] = '',
      [vim.diagnostic.severity.INFO] = '',
      [vim.diagnostic.severity.HINT] = '',
    },
  },
})

-- 打开诊断窗口
utils.create_keymaps('n', {
  ['<m-d>'] = { rhs = vim.diagnostic.open_float, desc = '打开诊断窗口' },
})

-- 启用 lsp
vim.lsp.enable({ 'emmylua_ls' })
