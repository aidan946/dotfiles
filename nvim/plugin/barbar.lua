vim.g.barbar_auto_setup = false
vim.pack.add { 'https://github.com/romgrk/barbar.nvim' }

package.preload['nvim-web-devicons'] = package.preload['nvim-web-devicons']
  or function()
    require('mini.icons').mock_nvim_web_devicons()
    return package.loaded['nvim-web-devicons']
  end

require('barbar').setup {
  animation = false,
  auto_hide = 1,
  icons = {
    button = false,
    diagnostics = {
      [vim.diagnostic.severity.ERROR] = { enabled = true, icon = '󰅚 ' },
      [vim.diagnostic.severity.WARN] = { enabled = true, icon = '󰀪 ' },
    },
  },
}

vim.keymap.set('n', '<S-l>', '<Cmd>BufferNext<CR>', { desc = 'Next Buffer' })
vim.keymap.set('n', '<S-h>', '<Cmd>BufferPrevious<CR>', { desc = 'Previous Buffer' })
vim.keymap.set('n', '<leader>br', '<Cmd>BufferCloseBuffersRight<CR>', { desc = 'Delete Buffers to the Right' })
vim.keymap.set('n', '<leader>bl', '<Cmd>BufferCloseBuffersLeft<CR>', { desc = 'Delete Buffers to the Left' })
vim.keymap.set('n', '<leader>bo', '<Cmd>BufferCloseAllButCurrent<CR>', { desc = 'Delete Other Buffers' })
