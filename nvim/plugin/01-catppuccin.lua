vim.pack.add { { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' } }

-- Keep generated data outside Home Manager's read-only lua/ and plugin/ trees.
local path = vim.fs.joinpath(vim.fs.dirname(vim.fn.stdpath 'config'), 'noctalia/generated/syntax.json')
local required = vim.split(
  'accent base blue crust flamingo green lavender mantle maroon mauve overlay0 overlay1 overlay2 peach pink red rosewater sapphire sky subtext0 subtext1 surface0 surface1 surface2 teal text yellow',
  ' '
)
local function decode_palette(contents)
  local ok, colors = pcall(vim.json.decode, contents)
  if not ok or type(colors) ~= 'table' then return end
  for _, key in ipairs(required) do
    if type(colors[key]) ~= 'string' or not colors[key]:match '^#%x%x%x%x%x%x$' then return end
  end
  return colors
end

local previous
local function apply_palette()
  local file = io.open(path, 'r')
  local contents = file and file:read '*a' or ''
  if file then
    file:close()
  end
  if contents == previous then return end

  -- Use stock Mocha on first launch, but keep a working theme during a rewrite.
  local palette = decode_palette(contents)
  if not palette and previous then return end
  palette = palette or {}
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
    nested = true, -- Let ColorScheme refresh the tabline and Lualine.
    callback = apply_palette,
  })
end
