vim.pack.add {
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.x' },
  'https://github.com/rafamadriz/friendly-snippets',
}
local make_stop = function()
  local au_opts = { pattern = '*:n', once = true }
  au_opts.callback = function()
    while MiniSnippets.session.get() do
      MiniSnippets.session.stop()
    end
  end
  vim.api.nvim_create_autocmd('ModeChanged', au_opts)
end
local opts = { pattern = 'MiniSnippetsSessionStart', callback = make_stop }
vim.api.nvim_create_autocmd('User', opts)

local snippets = require 'mini.snippets'
-- friendly-snippets files these languages under other names. The typescript entry also skips its Angular snippets.
local lang_patterns = {
  bash = { 'shell/shell.json' },
  tsx = { 'javascript/typescript.json', 'javascript/react-ts.json' },
  typescript = { 'javascript/typescript.json' },
}
snippets.setup { snippets = { snippets.gen_loader.from_lang { lang_patterns = lang_patterns } } }

require('blink.cmp').setup {
  keymap = {
    preset = 'default',
  },
  appearance = {
    nerd_font_variant = 'mono',
  },
  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 500 },
  },
  cmdline = {
    completion = {
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ':'
        end,
      },
      list = { selection = { preselect = false } },
    },
  },
  sources = {
    default = { 'lsp', 'omni', 'path', 'snippets', 'buffer' },
    per_filetype = {
      lua = { inherit_defaults = true, 'lazydev' },
    },
    providers = {
      lsp = { fallbacks = {} },
      omni = {
        -- Neovim 0.13 sets the LSP omnifunc as a function, which blink's own check misses.
        enabled = function()
          local omnifunc = vim.bo.omnifunc
          return type(omnifunc) == 'string' and omnifunc ~= '' and omnifunc ~= 'v:lua.vim.lsp.omnifunc'
        end,
      },
      lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
    },
  },
  snippets = { preset = 'mini_snippets' },
  fuzzy = { implementation = 'prefer_rust_with_warning' },
  signature = { enabled = true },
}
