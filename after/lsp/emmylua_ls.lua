-- 获取库路径
local get_library = function()
  local library = vim.api.nvim_get_runtime_file('lua/', true)
  local config = vim.fs.joinpath(vim.fn.stdpath('config'), 'lua/')
  return vim.tbl_filter(function(path) return path ~= config end, library)
end

-- 保存原生 textDocument/inlayHint 处理器
local original_textDocument_inlayHint = vim.lsp.handlers['textDocument/inlayHint']

return {
  cmd = { 'emmylua_ls' },
  filetypes = { 'lua' },
  root_markers = {
    { '.emmyrc.json', '.emmyrc.lua', '.luarc.json', '.luarc.jsonc' },
    { '.luacheckrc', '.stylua.toml', 'stylua.toml', 'selene.toml', 'selene.yml' },
    { '.git' },
  },
  settings = {
    emmylua = {
      runtime = {
        version = 'LuaJIT',
        requirePattern = { '?.lua', '?/init.lua' },
      },
      diagnostics = { diagnosticInterval = vim.o.updatetime },
      workspace = {
        ignoreDir = { '.git' },
        library = get_library(),
        workspaceRoots = { './lua' },
      },
      hint = { enable = true },
      semanticTokens = { enable = true },
    },
  },
  handlers = {
    ['textDocument/inlayHint'] = function(err, result, ctx)
      if result and type(result) == 'table' then
        for _, resp in ipairs(result) do
          resp.paddingLeft = false -- 移除 inlay hint 左侧填充
        end
      end
      original_textDocument_inlayHint(err, result, ctx)
    end,
  },
}
