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

-- 启用 lsp
vim.lsp.enable({ 'emmylua_ls' })
