local M = {}

-- 需要开启文本包裹的文件类型
local textwrap_ft = {
  gitcommit = true,
  gitrebase = true,
  markdown = true,
  text = true,
}

-- 文本包裹开启与否的相关配置
local textwrap_config = {
  [true] = {
    wrap = true,
    linebreak = true,
    showbreak = '󱞵',
    colorcolumn = '',
  },
  [false] = {
    wrap = false,
    linebreak = false,
    showbreak = '',
  },
}

-- 手动切换文本包裹
function M.toggle_textwrap()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local wo, colorcolumn = vim.wo[win][0], vim.b[buf].saved_colorcolumn
  wo.colorcolumn = not wo.wrap and '' or colorcolumn
  for key, value in pairs(textwrap_config[not wo.wrap]) do
    wo[key] = value
  end
end

-- 自动切换文本包裹
function M.auto_toggle_textwrap(win, buf)
  local wo, b = vim.wo[win][0], vim.b[buf]
  b.saved_colorcolumn = wo.colorcolumn -- 保存局部 colorcolumn 修改之前的值, 以供手动切换使用
  local is_textwrap = textwrap_ft[vim.bo[buf].filetype] or false
  for key, value in pairs(textwrap_config[is_textwrap]) do
    wo[key] = value
  end
end

-- 仅在代码模式中进入/离开 insert 模式后, 开启/关闭"垂直标尺"
function M.auto_toggle_colorcolumn(win, buf, event)
  if not textwrap_ft[vim.bo[buf].filetype] then
    local wo = vim.wo[win][0]
    if event == 'InsertEnter' then
      wo.colorcolumn = ''
    elseif event == 'InsertLeave' then
      wo.colorcolumn = vim.b[buf].saved_colorcolumn
    end
  end
end

-- 自定义自动命令创建函数
local group = vim.api.nvim_create_augroup('user.autocmds', {})
function M.create_autocmd(event, opts)
  opts = vim.tbl_extend('force', { group = group }, opts)
  vim.api.nvim_create_autocmd(event, opts)
end

-- 自定义按键映射创建函数
function M.create_keymaps(mode, keymaps)
  for lhs, keymap in pairs(keymaps) do
    local rhs = '<nop>'
    rhs, keymap.rhs = keymap.rhs, nil
    keymap = vim.tbl_extend('force', { silent = true }, keymap)
    vim.keymap.set(mode, lhs, rhs, keymap)
  end
end

-- 设置指定 buffer 使用 2 格空格缩进
function M.use_2_space_indent(buf)
  local b, bo = vim.b[buf], vim.bo[buf]
  local prev_undo_ftplugin = b.undo_ftplugin or ''
  local separator = prev_undo_ftplugin ~= '' and '\n ' or ''
  local undo_ftplugin = 'setlocal tabstop=' .. bo.tabstop
  b.undo_ftplugin = prev_undo_ftplugin .. separator .. undo_ftplugin
  bo.tabstop = 2
end

-- 配置代码折叠
function M.set_foldexpr(win, buf, expr)
  local wo, b = vim.wo[win][0], vim.b[buf]
  if expr == vim.treesitter.foldexpr then
    if not b.did_foldexpr then
      wo.foldexpr = expr
      b.did_foldexpr = true
    end
  elseif expr == vim.lsp.foldexpr then
    wo.foldexpr = expr
    b.did_foldexpr = true
  else
    vim.api.nvim_echo({
      { ' foldexpr ', 'DiagnosticVirtualTextWarn' },
      {  ' 未知的代码折叠表达式', 'WarningMsg' },
    }, false, {})
  end
end

-- 必需依赖检测
function M.dependencies_check(plugin, dependencies)
  for _, dependency in pairs(dependencies) do
    if vim.fn.executable(dependency) == 0 then
      vim.api.nvim_echo({
        { (' %s '):format(plugin), 'DiagnosticVirtualTextWarn' },
        { (' 缺失必需依赖 %s'):format(dependency), 'WarningMsg' },
      }, true, {})
      return false
    end
  end
  return true
end

return M
