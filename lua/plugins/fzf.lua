local dependencies = { 'fzf', 'rg', 'fd' }
for _, dependency in pairs(dependencies) do
  if vim.fn.executable(dependency) == 0 then
    return vim.api.nvim_echo({
      { '[Fzf-lua] ', 'LineNr' },
      { ('Missing required dependency %s.'):format(dependency), 'DiagnosticWarn' },
    }, true, {})
  end
end

local fzf = require('fzf-lua')
local utils = require('utils')

local actions = fzf.actions

fzf.setup({
  winopts = {
    backdrop = 100,
    title_pos = 'left',
    title_flags = false,
    preview = {
      default = function()
        return vim.o.columns >= 120 and 'builtin' or false
      end,
      horizontal = 'right:60%',
      layout = 'horizontal',
      title_pos = 'left',
    },
  },
  keymap = {
    builtin = {
      false,
      ['<m-q>'] = 'hide',
      ['<m-n>'] = 'preview-down',
      ['<m-p>'] = 'preview-up',
      ['<m-d>'] = 'preview-page-down',
      ['<m-u>'] = 'preview-page-up',
    },
    fzf = { false, ['alt-x'] = 'abort' },
  },
  actions = {
    files = {
      false,
      enter = actions.file_edit,
      ['alt-j'] = actions.file_split,
      ['alt-l'] = actions.file_vsplit,
      ['alt-h'] = actions.toggle_hidden,
    },
  },
  files = {
    ignore_current_file = true,
    hidden = false,
    no_ignore = true,
  },
  marks = {
    actions = {
      enter = actions.goto_mark,
      ['alt-j'] = actions.goto_mark_split,
      ['alt-l'] = actions.goto_mark_vsplit,
    },
  },
  grep = { input_prompt = 'Grep For: ' },
})

utils.keymap('n', '<leader>fr', fzf.resume)
utils.keymap('n', '<leader>ff', fzf.files)
utils.keymap('n', '<leader>fm', fzf.marks)
utils.keymap('n', '<leader>fg', fzf.grep)
