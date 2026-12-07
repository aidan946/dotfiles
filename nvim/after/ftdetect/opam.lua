vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = { '*.opam', 'opam' },
  callback = function()
    vim.bo.filetype = 'opam'
  end,
})
