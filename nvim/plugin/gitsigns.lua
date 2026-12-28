vim.pack.add { 'https://github.com/lewis6991/gitsigns.nvim' }

local gitsigns = require 'gitsigns'

local signs = {
  add = { text = '▎' },
  change = { text = '▎' },
  delete = { text = '' },
}

gitsigns.setup {
  signs = signs,
  signs_staged = signs,
  on_attach = function(buf)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    for lhs, target in pairs { [']h'] = 'next', ['[h'] = 'prev', [']H'] = 'last', ['[H'] = 'first' } do
      map('n', lhs, function()
        gitsigns.nav_hunk(target)
      end, target:gsub('^%l', string.upper) .. ' Hunk')
    end

    map('n', '<leader>hs', gitsigns.stage_hunk, 'Stage/Unstage Hunk')
    map('n', '<leader>hr', gitsigns.reset_hunk, 'Reset Hunk')
    map('x', '<leader>hs', function()
      gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, 'Stage/Unstage Selection')
    map('x', '<leader>hr', function()
      gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, 'Reset Selection')
    map('n', '<leader>hS', gitsigns.stage_buffer, 'Stage Buffer')
    map('n', '<leader>hp', gitsigns.preview_hunk, 'Preview Hunk')
    map('n', '<leader>go', gitsigns.preview_hunk_inline, 'Preview Hunk Inline')
    map('n', '<leader>hb', gitsigns.toggle_current_line_blame, 'Toggle Inline Blame')
    map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, 'Hunk')
  end,
}
