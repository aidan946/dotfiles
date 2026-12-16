vim.pack.add { 'https://github.com/MagicDuck/grug-far.nvim' }
require('grug-far').setup { headerMaxWidth = 80 }

local function open()
  local ext = vim.bo.buftype == '' and vim.fn.expand '%:e'
  require('grug-far').open {
    transient = true,
    prefills = {
      filesFilter = ext and ext ~= '' and '*.' .. ext or nil,
    },
  }
end

vim.api.nvim_create_user_command('GrugFar', open, {})
vim.keymap.set({ 'n', 'v' }, '<leader>sr', open, { desc = 'Search and Replace' })
