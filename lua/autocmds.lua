local utils = require('utils')

local create_autocmd = utils.create_autocmd

create_autocmd('UIEnter', {
  callback = function()
    vim.o.clipboard = 'unnamedplus'
  end,
})

create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank({ higroup = 'Visual', timeout = 250 })
  end,
})

local prose_ft = { 'markdown', 'text' }

create_autocmd('FileType', {
  pattern = prose_ft,
  callback = function()
    utils.toggle_textwrap(true)
  end,
})

create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
  callback = function(event)
    local ft = vim.bo[event.buf].filetype
    if not vim.list_contains(prose_ft, ft) then
      local win = vim.api.nvim_get_current_win()
      local column = event.event == 'InsertEnter' and '' or '100'
      vim.wo[win].colorcolumn = column
    end
  end,
})

local space2_ft = {
  'lua', 'html', 'css', 'scss', 'javascript', 'typescript', 'javascriptreact',
  'typescriptreact', 'vue', 'xml', 'yaml', 'json', 'jsonc',
}

create_autocmd('FileType', {
  pattern = space2_ft,
  callback = function(event)
    vim.bo[event.buf].tabstop = 2
    vim.bo[event.buf].shiftwidth = 2
  end,
})

local skip_restore_cursor_ft = vim.tbl_extend(
  'force', utils.ui2_ft, utils.plugin_ft, {
    gitcommit = true,
    gitrebase = true,
  }
)

create_autocmd('BufReadPost', {
  callback = function(event)
    if not vim.b[event.buf].did_restore_cursor then
      local ft = vim.filetype.match({ buf = event.buf })
      if not skip_restore_cursor_ft[ft] then
        local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(event.buf)
        if mark[1] >= 1 and mark[1] <= lcount then
          vim.api.nvim_win_set_cursor(0, mark)
          vim.b[event.buf].did_restore_cursor = true
        end
      end
    end
  end,
})
