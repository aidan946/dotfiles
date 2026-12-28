vim.pack.add { 'https://github.com/stevearc/conform.nvim' }

require('conform').setup {
  notify_on_error = true,
  format_on_save = function(bufnr)
    local ft = vim.bo[bufnr].filetype
    if vim.g.disable_autoformat or ft == 'c' or ft == 'cpp' then
      return nil
    end
    return { timeout_ms = 500, lsp_format = 'fallback' }
  end,
  formatters_by_ft = {
    lua = { 'stylua' },
    kdl = { 'kdlfmt' },
    ocaml = { 'ocamlformat' },
    ocamlinterface = { 'ocamlformat' },
    vue = { 'eslint_d' },
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
  require('conform').format { async = true, lsp_format = 'fallback' }
end, { desc = '[F]ormat buffer' })
