vim.pack.add {
  'https://github.com/alker0/chezmoi.vim',
}

vim.g['chezmoi#use_external'] = 'chezmoi'
vim.g['chezmoi#use_tmp_buffer'] = true

vim.cmd.runtime { 'filetype.vim', bang = true }

vim.api.nvim_create_autocmd('FileType', {
  pattern = '*chezmoitmpl',
  callback = function(args)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) and vim.bo[args.buf].filetype:match 'chezmoitmpl$' then
        vim.bo[args.buf].syntax = vim.bo[args.buf].filetype
      end
    end)
  end,
})
