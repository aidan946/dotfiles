vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = { 'dune', 'dune-project', 'dune-workspace', 'jbuild', 'jbuild-ignore' },
  callback = function()
    vim.bo.filetype = 'dune'
  end,
})
