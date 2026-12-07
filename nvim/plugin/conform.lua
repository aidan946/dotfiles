vim.pack.add { 'https://github.com/stevearc/conform.nvim' }

require('conform').setup {
  notify_on_error = false,
  format_on_save = function(bufnr)
    local disable_filetypes = { c = true, cpp = true }
    if disable_filetypes[vim.bo[bufnr].filetype] then
      return nil
    else
      return {
        timeout_ms = 500,
        lsp_format = 'fallback',
      }
    end
  end,
  formatters_by_ft = {
    eruby = { 'erb_format' },
    lua = { 'stylua' },
    ocaml = { 'ocamlformat' },
    ocamlinterface = { 'ocamlformat' },
    vue = { 'eslint_d' },
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
  require('conform').format { async = true, lsp_format = 'fallback' }
end, { desc = '[F]ormat buffer' })

vim.api.nvim_create_user_command('ConformInfo', function()
  require('conform').format()
end, {})
