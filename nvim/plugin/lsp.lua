vim.pack.add {
  'https://github.com/folke/lazydev.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/j-hui/fidget.nvim',
}

require('fidget').setup {}
require('lazydev').setup {
  library = { { path = 'snacks.nvim', words = { 'Snacks' } } },
}

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('<leader>ca', function()
      require('tiny-code-action').code_action {}
    end, 'Code Action', { 'n', 'x' })
    map('<leader>cA', function()
      require('tiny-code-action').code_action { context = { only = { 'source' } } }
    end, 'Source Actions')
    map('<leader>co', function()
      require('tiny-code-action').code_action { context = { only = { 'source.organizeImports' } }, apply = true }
    end, 'Organize Imports')
    map('grI', function()
      Snacks.picker.lsp_incoming_calls()
    end, 'Incoming Calls')
    map('grO', function()
      Snacks.picker.lsp_outgoing_calls()
    end, 'Outgoing Calls')
    map('grr', function()
      Snacks.picker.lsp_references()
    end, '[G]oto [R]eferences')
    map('gri', function()
      Snacks.picker.lsp_implementations()
    end, '[G]oto [I]mplementation')
    local function definition()
      Snacks.picker.lsp_definitions()
    end
    map('gd', definition, 'Go to Definition')
    map('grd', definition, 'Go to Definition')
    map('grD', function()
      Snacks.picker.lsp_declarations()
    end, '[G]oto [D]eclaration')
    map('gO', function()
      Snacks.picker.lsp_symbols()
    end, 'Open Document Symbols')
    map('gW', function()
      Snacks.picker.lsp_workspace_symbols()
    end, 'Open Workspace Symbols')
    map('grt', function()
      Snacks.picker.lsp_type_definitions()
    end, '[G]oto [T]ype Definition')
  end,
})

for key, severity in pairs { e = 'ERROR', w = 'WARN' } do
  for prefix, direction in pairs { ['['] = -1, [']'] = 1 } do
    local label = direction == 1 and 'Next ' or 'Previous '
    vim.keymap.set('n', prefix .. key, function()
      vim.diagnostic.jump { count = direction * vim.v.count1, severity = vim.diagnostic.severity[severity] }
    end, { desc = label .. (key == 'e' and 'Error' or 'Warning') })
  end
end

vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
  virtual_text = false,
}

local servers = {
  bashls = {},
  clangd = {},
  eslint = {
    settings = {
      workingDirectories = { mode = 'auto' },
      format = { enable = true },
    },
  },
  expert = {},
  gopls = {},
  lua_ls = {
    settings = {
      Lua = {
        completion = {
          callSnippet = 'Replace',
        },
      },
    },
  },
  nixd = {},
  ocamllsp = {},
  ols = {},
  ruff = {},
  rust_analyzer = {},
  ty = {},
  vtsls = {},
  zls = {},
}

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

vim.lsp.enable 'gleam'

vim.lsp.config('roc', {
  cmd = { 'roc', 'experimental-lsp' },
  filetypes = { 'roc' },
  root_markers = { 'main.roc', '.git' },
})
vim.lsp.enable 'roc'

vim.lsp.config('blood', {
  cmd = { 'blood', 'lsp' },
  filetypes = { 'blood' },
  root_dir = function(bufnr, on_dir)
    local name = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(name, 'workspace.blood') or vim.fs.root(name, 'package.blood') or vim.fs.root(name, '.git')
    if root then
      on_dir(root)
    end
  end,
})
vim.lsp.enable 'blood'
