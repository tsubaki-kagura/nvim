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
    colorcolumn = '',
  },
  [false] = {
    wrap = false,
    linebreak = false,
  },
}

-- 切换文本包裹
function M.toggle_textwrap(win, buf)
  local wo, bo = vim.wo[win][0], vim.bo[buf]
  local is_textwrap = textwrap_ft[bo.filetype] or false
  for key, value in pairs(textwrap_config[is_textwrap]) do
    wo[key] = value
  end
  if not is_textwrap then -- 仅在代码模式中保存 saved_colorcolumn 变量
    vim.b[buf].saved_colorcolumn = wo.colorcolumn
  end
end

-- 在 insert 模式中自动切换文本包裹
function M.auto_toggle_textwrap_in_insert(win, buf, event)
  if not textwrap_ft[vim.bo[buf].filetype] then
    local wo = vim.wo[win][0]
    if event == 'InsertEnter' then
      wo.colorcolumn = ''
    elseif event == 'InsertLeave' then
      wo.colorcolumn = vim.b[buf].saved_colorcolumn
    end
  end
end

return M
