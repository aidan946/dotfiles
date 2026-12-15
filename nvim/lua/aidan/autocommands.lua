local events = { 'TextYankPost' }
if vim.fn.exists '##TextPutPost' == 1 then
  table.insert(events, 'TextPutPost')
end

vim.api.nvim_create_autocmd(events, {
  desc = 'Highlight yanked and pasted text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    local highlight = vim.hl.hl_op or vim.hl.on_yank
    highlight()
  end,
})
