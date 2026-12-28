vim.pack.add {
  'https://github.com/alker0/chezmoi.vim',
}

-- Avoid running chezmoi source-path when this config is linked from the source tree.
local root = vim.fs.dirname(vim.fn.resolve(vim.fn.stdpath 'config'))
if vim.uv.fs_stat(root .. '/.chezmoi.toml.tmpl') then
  vim.g['chezmoi#source_dir_path'] = root
else
  vim.g['chezmoi#use_external'] = 'chezmoi'
end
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
