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
        library = vim.api.nvim_get_runtime_file('lua/', true),
      }
    },
  },
}
