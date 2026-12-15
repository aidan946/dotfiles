vim.pack.add {
  'https://github.com/folke/lazydev.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/j-hui/fidget.nvim',
}

require('fidget').setup {}

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
    map('<leader>ca', function()
      require('tiny-code-action').code_action {}
    end, '[G]oto Code [A]ction', { 'n', 'x' })
    map('grr', function()
      Snacks.picker.lsp_references()
    end, '[G]oto [R]eferences')
    map('gri', function()
      Snacks.picker.lsp_implementations()
    end, '[G]oto [I]mplementation')
    map('grd', function()
      Snacks.picker.lsp_definitions()
    end, '[G]oto [D]efinition')
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
    map('gO', function()
      Snacks.picker.lsp_symbols()
    end, 'Open Document Symbols')
    map('gW', function()
      Snacks.picker.lsp_workspace_symbols()
    end, 'Open Workspace Symbols')
    map('grt', function()
      Snacks.picker.lsp_type_definitions()
    end, '[G]oto [T]ype Definition')

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>th', function()
        local filter = { bufnr = event.buf }
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
      end, '[T]oggle Inlay [H]ints')
    end
  end,
})

-- Keep one set of highlights per buffer until the last supporting client leaves.
local highlights = vim.api.nvim_create_augroup('lsp-highlight', { clear = true })
vim.api.nvim_create_autocmd({ 'LspAttach', 'LspDetach' }, {
  group = vim.api.nvim_create_augroup('lsp-highlight-clients', { clear = true }),
  callback = function(event)
    local opts = { group = highlights, buffer = event.buf }
    local clients = vim.lsp.get_clients { bufnr = event.buf, method = 'textDocument/documentHighlight' }
    local supported = vim.iter(clients):any(function(client)
      return event.event ~= 'LspDetach' or client.id ~= event.data.client_id
    end)
    local active = #vim.api.nvim_get_autocmds(opts) > 0
    if supported == active then
      return
    end
    if not supported then
      vim.api.nvim_clear_autocmds(opts)
      vim.api.nvim_buf_call(event.buf, vim.lsp.buf.clear_references)
      return
    end
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      buffer = event.buf,
      group = highlights,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
      buffer = event.buf,
      group = highlights,
      callback = vim.lsp.buf.clear_references,
    })
  end,
})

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
  vtsls = {},
  zls = {},
}

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

vim.lsp.config('lua_ls', {
  on_init = function(client)
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
      runtime = {
        version = 'LuaJIT',
        path = { 'lua/?.lua', 'lua/?/init.lua' },
      },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file('', true),
      },
    })
  end,
  settings = {
    Lua = {},
  },
})

vim.lsp.enable 'gleam'

vim.lsp.config('roc', {
  cmd = { 'roc', 'experimental-lsp' },
  filetypes = { 'roc' },
  root_markers = { 'main.roc', '.git' },
})
vim.lsp.enable 'roc'
