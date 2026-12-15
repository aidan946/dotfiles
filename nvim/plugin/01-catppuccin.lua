vim.pack.add { { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' } }

-- Keep generated data outside Home Manager's read-only lua/ and plugin/ trees.
local path = vim.fs.joinpath(vim.fs.dirname(vim.fn.stdpath 'config'), 'noctalia/generated/syntax.json')
local previous
local function apply_palette()
  local file = io.open(path, 'r')
  local contents = file and file:read '*a' or ''
  if file then
    file:close()
  end
  if contents == previous then return end

  local palette = {}
  if contents ~= '' then
    local ok, colors = pcall(vim.json.decode, contents)
    if ok and type(colors) == 'table' then
      palette = colors
    end
  end
  -- The statusline's normal mode follows the wallpaper accent rather than blue.
  local accent = palette.accent
  palette.accent = nil
  require('catppuccin').setup {
    transparent_background = true,
    color_overrides = { all = palette },
    integrations = {
      lualine = {
        all = function()
          if not accent then return {} end
          return {
            normal = { a = { bg = accent }, b = { fg = accent } },
            inactive = { a = { fg = accent } },
          }
        end,
      },
    },
  }
  vim.cmd.colorscheme 'catppuccin-nvim'
  previous = contents
end

apply_palette()
if vim.fn.has 'linux' == 1 then
  vim.api.nvim_create_autocmd('FocusGained', {
    group = vim.api.nvim_create_augroup('noctalia-palette', { clear = true }),
    callback = apply_palette,
  })
end
