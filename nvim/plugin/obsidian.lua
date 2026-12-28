vim.pack.add { 'https://github.com/obsidian-nvim/obsidian.nvim' }

require('obsidian').setup {
  picker = { name = 'snacks.picker' },
  ui = { enable = false },
  sync = {
    enabled = false,
  },
  legacy_commands = false,
  workspaces = {
    {
      name = 'personal',
      path = vim.env.OBSIDIAN_VAULT or '~/obsidian/personal',
    },
  },
}
