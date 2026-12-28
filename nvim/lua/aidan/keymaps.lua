vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

vim.keymap.set('n', '<leader>qq', '<cmd>qa<cr>', { desc = 'Quit all' })
vim.keymap.set('n', '<leader>-', '<C-W>s', { desc = 'Split Window Below' })
vim.keymap.set('n', '<leader>|', '<C-W>v', { desc = 'Split Window Right', remap = true })

vim.keymap.set(
  'n',
  '<Esc>',
  '<Cmd>nohlsearch<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace("nvim.multicursor"), 0, -1)<CR>',
  { desc = 'Clear search highlight and multicursors' }
)

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<leader>qf', vim.diagnostic.setqflist, { desc = 'Open diagnostic [Q]uickfix list' })

vim.keymap.set({ 'n', 'i', 'x', 's' }, '<C-s>', '<Cmd>write<CR><Esc>', { desc = 'Save File' })
vim.keymap.set('x', '<', '<gv', { desc = 'Indent Left and Reselect' })
vim.keymap.set('x', '>', '>gv', { desc = 'Indent Right and Reselect' })
vim.keymap.set('n', 'J', function()
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.cmd.normal { vim.v.count1 .. 'J', bang = true }
  vim.api.nvim_win_set_cursor(0, cursor)
end, { desc = 'Join Lines and Keep Cursor Position' })

for _, key in ipairs { 'j', 'k' } do
  vim.keymap.set({ 'n', 'x' }, key, function()
    return vim.v.count == 0 and 'g' .. key or key
  end, { expr = true, desc = key == 'j' and 'Down Screen Line' or 'Up Screen Line' })
end
