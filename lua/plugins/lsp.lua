local utils = require('utils')

-- 配置符号列常驻
vim.o.signcolumn = 'yes'

-- 配置 lsp 通用基础功能
utils.create_autocmd('LspAttach', {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then return end

    -- 启用行内参数提示
    if client:supports_method('textDocument/inlayHint', event.buf) then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end

    -- 启用基于 lsp 的代码折叠
    if client:supports_method('textDocument/foldingRange', event.buf) then
      vim.wo[event.win][0].foldmethod = 'expr'
      utils.set_foldexpr(event.win, event.buf, vim.lsp.foldexpr)
      vim.wo[event.win][0].foldlevel = 99
    end

    -- 创建局部 lsp 按键映射(insert 模式)
    utils.create_keymaps('i', {
      ['<m-s>'] = { rhs = vim.lsp.buf.signature_help, desc = '显示函数签名及其文档', buf = event.buf }
    })

    -- 创建局部 lsp 按键映射(normal 模式)
    utils.create_keymaps('n', {
      grn = { rhs = vim.lsp.buf.rename, desc = '符号重命名', buf = event.buf },
      gra = { rhs = vim.lsp.buf.code_action, desc = '执行代码操作', buf = event.buf },
      grt = { rhs = vim.lsp.buf.type_definition, desc = '跳转到类定义', buf = event.buf },
      grd = { rhs = vim.lsp.buf.definition, desc = '跳转到定义', buf = event.buf },
      grD = { rhs = vim.lsp.buf.declaration, desc = '跳转到声明', buf = event.buf },
      gri = { rhs = vim.lsp.buf.implementation, desc = '跳转到实现', buf = event.buf },
    })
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
