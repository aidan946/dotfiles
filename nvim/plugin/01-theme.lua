local path = vim.fs.joinpath(vim.fs.dirname(vim.fn.stdpath 'config'), 'theme', 'nvim.lua')
local current
local function apply_theme()
  if not vim.uv.fs_stat(path) then return end
  local theme = dofile(path)
  if current == theme.name then return end
  vim.opt.runtimepath:prepend(theme.path)
  vim.o.background = theme.mode
  vim.cmd.colorscheme(theme.name)
  current = theme.name
end

apply_theme()
vim.api.nvim_create_autocmd('FocusGained', {
  group = vim.api.nvim_create_augroup('editor-theme', { clear = true }),
  nested = true,
  callback = apply_theme,
})
