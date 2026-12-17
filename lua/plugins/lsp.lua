local utils = require('utils')

-- 配置符号列常驻
vim.o.signcolumn = 'yes'

-- 配置 lsp 通用基础功能
utils.create_autocmd('LspAttach', {
  callback = function(event)
    local buf, client_id = event.buf, event.data.client_id
    local client = vim.lsp.get_client_by_id(client_id)
    if client:supports_method('textDocument/inlayHint', buf) then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf })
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
    vim.api.nvim_echo({
      { (' %s '):format(client.name), 'DiagnosticVirtualTextInfo' },
      { progress and (' %d%%'):format(progress) or '', 'DiagnosticFloatingWarn' },
      { '', 'DiagnosticFloatingWarn' },
      { (' %s '):format(value.message) },
    }, false, {
      title = (' %s %s'):format(get_spinner(), 'LSP'),
      id = ('%s-%d'):format(client.name, event.data.params.token),
      kind = 'progress',
      source = ('vim.lsp(%s)'):format(client.name),
      status = value.kind ~= 'end' and 'running' or 'success',
    })
  end,
})

-- 启用 lsp
vim.lsp.enable({ 'emmylua_ls' })
