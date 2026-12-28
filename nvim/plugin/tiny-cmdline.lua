vim.pack.add { 'https://github.com/rachartier/tiny-cmdline.nvim' }

vim.o.cmdheight = 0
local function ft_icon(ft)
  return function()
    return require('mini.icons').get('filetype', ft) -- icon, highlight group
  end
end

require('tiny-cmdline').setup {
  on_reposition = require('tiny-cmdline').adapters.blink,
  replace_prompt = true,
  title = {
    formats = {
      { type = ':', pattern = { '^%s*lua%s+', '^%s*lua%s*=', '^%s*=' }, title = ' Lua ', symbol = ft_icon 'lua' },
      { type = ':', pattern = '^%s*!', title = ' Shell ', symbol = ft_icon 'sh' },
      { type = ':', pattern = '^%s*he?l?p?%s+', title = ' Help ', symbol = ft_icon 'help' },
      { type = '=', title = ' Expression ', symbol = '=' },
      { title = ' CmdLine ', symbol = '>', symbol_hl = 'DiagnosticSignInfo' },
    },
  },
}
