vim.pack.add {
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
}

-- Kitty and Ghostty use Radon for italic text.
require('catppuccin').setup { styles = { comments = { 'italic' } } }

vim.cmd.colorscheme 'catppuccin-mocha'
