local tabline = require 'mini.tabline'

local diagnostic_icons = {
  [vim.diagnostic.severity.ERROR] = '󰅚 ',
  [vim.diagnostic.severity.WARN] = '󰀪 ',
}

tabline.setup {
  show_icons = true,
  tabpage_section = 'right',
  format = function(buf_id, label)
    local is_current = buf_id == vim.api.nvim_get_current_buf()
    local indicator = is_current and '▎' or ' '

    local diagnostics = ''
    local counts = vim.diagnostic.count(buf_id)
    for _, severity in ipairs { vim.diagnostic.severity.ERROR, vim.diagnostic.severity.WARN } do
      if (counts[severity] or 0) > 0 then
        diagnostics = diagnostics .. diagnostic_icons[severity] .. counts[severity] .. ' '
      end
    end

    local modified = vim.bo[buf_id].modified and '● ' or '  '
    return indicator .. tabline.default_format(buf_id, label) .. diagnostics .. modified
  end,
}

vim.cmd [[
  function! MiniTablineSwitchBuffer(buf_id, clicks, button, mod)
    if a:button ==# 'r' || a:button ==# 'm'
      call v:lua.Snacks.bufdelete(a:buf_id)
    else
      execute 'buffer' a:buf_id
    endif
  endfunction
]]

local function set_highlights()
  local function face(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false })
  end
  local normal, muted, panel = face('Normal'), face('Comment'), face('NormalFloat')
  local accent = face('Function').fg or normal.fg
  local hl = function(name, opts)
    vim.api.nvim_set_hl(0, name, opts)
  end

  hl('MiniTablineCurrent', { fg = normal.fg, bg = normal.bg, bold = true, italic = true })
  hl('MiniTablineVisible', { fg = normal.fg, bg = panel.bg })
  hl('MiniTablineHidden', { fg = muted.fg, bg = panel.bg })
  hl('MiniTablineModifiedCurrent', { link = 'MiniTablineCurrent' })
  hl('MiniTablineModifiedVisible', { link = 'MiniTablineVisible' })
  hl('MiniTablineModifiedHidden', { link = 'MiniTablineHidden' })
  hl('MiniTablineFill', { bg = normal.bg })
  hl('MiniTablineTrunc', { fg = muted.fg, bg = normal.bg })
  hl('MiniTablineTabpagesection', { fg = accent, bg = panel.bg, bold = true })
end

set_highlights()

local group = vim.api.nvim_create_augroup('aidan-tabline', { clear = true })

vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_highlights })

local function update_visibility()
  local listed = #vim.fn.getbufinfo { buflisted = 1 }
  vim.o.showtabline = (listed > 1 or vim.fn.tabpagenr '$' > 1) and 2 or 0
end

vim.api.nvim_create_autocmd({ 'BufAdd', 'BufDelete', 'BufEnter', 'TabEnter', 'TabClosed', 'OptionSet' }, {
  group = group,
  callback = function(ev)
    if ev.event == 'OptionSet' and ev.match ~= 'buflisted' then
      return
    end
    vim.schedule(update_visibility)
  end,
})
update_visibility()

vim.api.nvim_create_autocmd('DiagnosticChanged', {
  group = group,
  callback = function()
    vim.cmd.redrawtabline()
  end,
})

vim.keymap.set('n', '<S-l>', '<Cmd>bnext<CR>', { desc = 'Next Buffer' })
vim.keymap.set('n', '<S-h>', '<Cmd>bprevious<CR>', { desc = 'Previous Buffer' })

local function delete_buffers(keep)
  local current = vim.api.nvim_get_current_buf()
  for _, info in ipairs(vim.fn.getbufinfo { buflisted = 1 }) do
    if not keep(info.bufnr, current) then
      Snacks.bufdelete(info.bufnr)
    end
  end
end

vim.keymap.set('n', '<leader>br', function()
  delete_buffers(function(buf, current)
    return buf <= current
  end)
end, { desc = 'Delete Buffers to the Right' })
vim.keymap.set('n', '<leader>bl', function()
  delete_buffers(function(buf, current)
    return buf >= current
  end)
end, { desc = 'Delete Buffers to the Left' })
vim.keymap.set('n', '<leader>bo', function()
  delete_buffers(function(buf, current)
    return buf == current
  end)
end, { desc = 'Delete Other Buffers' })
