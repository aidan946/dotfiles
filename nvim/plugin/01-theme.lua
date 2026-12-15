vim.pack.add { { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' } }

-- The theme is picked by `my.editorTheme` in nix/common.nix, which writes its
-- name to ~/.config/editor-theme. Without that file this is stock Mocha.
-- Keep generated data outside Home Manager's read-only lua/ and plugin/ trees.
local config_home = vim.fs.dirname(vim.fn.stdpath 'config')
local theme_path = vim.fs.joinpath(config_home, 'editor-theme')
local palette_path = vim.fs.joinpath(config_home, 'noctalia/generated/syntax.json')
local required = vim.split(
  'accent base blue crust flamingo green lavender mantle maroon mauve overlay0 overlay1 overlay2 peach pink red rosewater sapphire sky subtext0 subtext1 surface0 surface1 surface2 teal text yellow',
  ' '
)

local function read(path)
  local file = io.open(path, 'r')
  if not file then return '' end
  local contents = file:read '*a' or ''
  file:close()
  return contents
end

local function decode_palette(contents)
  local ok, colors = pcall(vim.json.decode, contents)
  if not ok or type(colors) ~= 'table' then return end
  for _, key in ipairs(required) do
    if type(colors[key]) ~= 'string' or not colors[key]:match '^#%x%x%x%x%x%x$' then return end
  end
  return colors
end

local previous
local function apply_theme()
  local theme = vim.trim(read(theme_path))
  if theme == '' then theme = 'catppuccin-mocha' end
  local contents = theme == 'wallpaper' and read(palette_path) or ''
  local state = theme .. '\n' .. contents
  if state == previous then return end

  local flavour = theme:match '^catppuccin%-(%a+)$' or 'mocha'
  local palette, accent
  if theme == 'wallpaper' then
    -- Use stock Mocha on first launch, but keep a working theme during a rewrite.
    palette = decode_palette(contents)
    if not palette and previous then return end
    if palette then
      -- The statusline's normal mode follows the wallpaper accent rather than blue.
      accent = palette.accent
      palette.accent = nil
    end
  end

  require('catppuccin').setup {
    flavour = flavour,
    transparent_background = true,
    color_overrides = palette and { all = palette } or {},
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
  vim.cmd.colorscheme('catppuccin-' .. flavour)
  previous = state
end

apply_theme()
-- Pick up a theme switch or a new wallpaper without restarting.
vim.api.nvim_create_autocmd('FocusGained', {
  group = vim.api.nvim_create_augroup('editor-theme', { clear = true }),
  nested = true, -- Let ColorScheme refresh the tabline and Lualine.
  callback = apply_theme,
})
