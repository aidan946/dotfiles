vim.pack.add { 'https://github.com/windwp/nvim-autopairs' }

require('nvim-autopairs').setup {
  check_ts = true,
  disable_filetype = { 'snacks_picker_input', 'fff_input' },
}

require('nvim-autopairs').get_rules("'")[1].not_filetypes = { 'ocaml' }
