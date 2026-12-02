local ui2 = require('vim._core.ui2')
local cmdline = require('tiny-cmdline')
local ui2_messages = require('vim._core.ui2.messages')
local ui2_cmdline = require('vim._core.ui2.cmdline')
local utils = require('utils')

vim.o.cmdheight = 0

ui2.enable({
  msg = {
    target = 'msg',
    targets = {
      emsg = 'pager',
      echoerr = 'pager',
      lua_print = 'pager',
      lua_error = 'pager',
      rpc_error = 'pager',
      list_cmd = 'pager',
      shell_cmd = 'pager',
      shell_out = 'pager',
      shell_ret = 'pager',
      shell_err = 'pager',
      verbose = 'pager',
    },
    msg = { height = 0.4, timeout = 5000 },
    pager = { height = 0.5 },
  },
})

cmdline.setup({
  position = { x = '50%', y = '25%' },
  title = { enabled = true, pos = 'left' },
})

local common_window_config = { title_pos = 'center', border = 'rounded' }
local nvim_win_set_config = vim.api.nvim_win_set_config

vim.api.nvim_win_set_config = function(win, config)
  if config.row ~= nil then
    if win == ui2.wins.pager then
      config = vim.tbl_extend(
        'force', config, common_window_config,
        { title = ' Pager ', row = config.row - 1 }
      )
    elseif win == ui2.wins.dialog then
      config = vim.tbl_extend(
        'force', config, common_window_config,
        { title = ' Dialog ', row = config.row - 1 }
      )
    elseif win == ui2.wins.msg then
      config = vim.tbl_extend(
        'force', config, common_window_config,
        { title = ' Message ', title_pos = 'left' }
      )
    end
  end
  return nvim_win_set_config(win, config)
end

local show_msg = ui2_messages.show_msg
local set_pos = ui2_messages.set_pos
local cmdline_show = ui2_cmdline.cmdline_show

local refit_msg = function()
  if vim.api.nvim_win_is_valid(ui2.wins.msg) then
    local lines, width = vim.api.nvim_buf_get_lines(ui2.bufs.msg, 0, -1, false), 1
    for _, line in ipairs(lines) do
      width = math.max(width, vim.fn.strdisplaywidth(line))
    end
    ui2_messages.msg.width = math.min(width, math.floor(vim.o.columns * 0.4))
    vim.api.nvim_win_set_width(ui2.wins.msg, ui2_messages.msg.width)
    if not vim.api.nvim_win_get_config(ui2.wins.msg).hide then
      set_pos('msg')
    end
  end
end

ui2_messages.show_msg = function(tgt, ...)
  local ret = show_msg(tgt, ...)
  if tgt == 'msg' then
    refit_msg()
  end
  return ret
end

ui2_messages.set_pos = function(tgt, ...)
  local ret = set_pos(tgt, ...)
  if tgt == nil or tgt == 'msg' then
    refit_msg()
  end
  return ret
end

ui2_cmdline.cmdline_show = function(content, pos, firstc, prompt, indent, level, hl_id)
  if firstc == '/' or firstc == '?' then
    firstc = firstc == '/' and 'Forward (󱞣):' or 'Backward (󱞿):'
    hl_id = vim.api.nvim_get_hl_id_by_name('SearchPrefix')
    indent = 1
  end
  return cmdline_show(content, pos, firstc, prompt, indent, level, hl_id)
end

utils.create_autocmd('FileType', {
  pattern = { 'pager', 'dialog', 'msg' },
  callback = function()
    vim.wo.winhighlight = 'Normal:MessageNormal'
    utils.toggle_textwrap(true)
  end,
})
