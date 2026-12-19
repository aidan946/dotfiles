-- The theme comes from ~/.config/dotfiles/theme/nvim.lua, which chezmoi writes
-- from .chezmoidata/themes.json (switch with `dots theme`).
local ok, theme = pcall(dofile, vim.fn.expand '~/.config/dotfiles/theme/nvim.lua')
if not ok then
  theme = { src = 'https://github.com/catppuccin/nvim', colorscheme = 'catppuccin-mocha' }
end

-- Name the plugin after its repository: catppuccin/nvim is catppuccin, folke/tokyonight.nvim is tokyonight.
local owner, repo = theme.src:match '([^/]+)/([^/]+)$'
local plugin = (repo == 'nvim' or repo == 'neovim') and owner or repo:gsub('%.nvim$', '')
vim.pack.add { { src = theme.src, name = plugin } }

-- Kitty and Ghostty use Radon for italic text.
if plugin == 'catppuccin' then
  require('catppuccin').setup { styles = { comments = { 'italic' } } }
elseif plugin == 'rose-pine' then
  require('rose-pine').setup { styles = { italic = true } }
end

vim.cmd.colorscheme(theme.colorscheme)
