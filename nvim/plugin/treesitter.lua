-- Queries ship with the plugin, so parsers must be rebuilt whenever it updates.
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd 'nvim-treesitter'
      end
      require('nvim-treesitter').update()
    end
  end,
})

vim.pack.add {
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
}

local parsers = {
  'bash',
  'c',
  'cmake',
  'cpp',
  'css',
  'diff',
  'eex',
  'elixir',
  'embedded_template',
  'fish',
  'git_config',
  'git_rebase',
  'gitattributes',
  'gitignore',
  'gleam',
  'go',
  'gomod',
  'gosum',
  'gotmpl',
  'heex',
  'haskell',
  'html',
  'html_tags',
  'javascript',
  'json',
  'latex',
  'lua',
  'luadoc',
  'make',
  'markdown',
  'markdown_inline',
  'nu',
  'ocaml',
  'ocaml_interface',
  'ocamllex',
  'odin',
  'python',
  'query',
  'regex',
  'roc',
  'rust',
  'scss',
  'sql',
  'svelte',
  'templ',
  'tsx',
  'typescript',
  'typst',
  'vim',
  'vimdoc',
  'vue',
  'yaml',
  'zsh',
  'zig',
}

-- Blood is not in nvim-treesitter's built-in parser list yet.
vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  callback = function()
    require('nvim-treesitter.parsers').blood = {
      install_info = {
        url = 'https://github.com/anomalyco/tree-sitter-blood',
      },
    }
  end,
})

require('nvim-treesitter.parsers').blood = {
  install_info = {
    url = 'https://github.com/anomalyco/tree-sitter-blood',
  },
}

require('nvim-treesitter').install(vim.list_extend(vim.deepcopy(parsers), { 'blood' }))

local filetypes = {}
for _, lang in ipairs(vim.list_extend(vim.deepcopy(parsers), { 'blood' })) do
  vim.list_extend(filetypes, vim.treesitter.language.get_filetypes(lang))
end
table.insert(filetypes, 'blood')

vim.api.nvim_create_autocmd('FileType', {
  pattern = filetypes,
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

require('nvim-treesitter-textobjects').setup {
  move = { set_jumps = true },
}

local moves = {
  { ']f', 'goto_next_start', '@function.outer', 'Next function start' },
  { ']c', 'goto_next_start', '@class.outer', 'Next class start' },
  { ']a', 'goto_next_start', '@parameter.inner', 'Next parameter start' },
  { ']F', 'goto_next_end', '@function.outer', 'Next function end' },
  { ']C', 'goto_next_end', '@class.outer', 'Next class end' },
  { ']A', 'goto_next_end', '@parameter.inner', 'Next parameter end' },
  { '[f', 'goto_previous_start', '@function.outer', 'Previous function start' },
  { '[c', 'goto_previous_start', '@class.outer', 'Previous class start' },
  { '[a', 'goto_previous_start', '@parameter.inner', 'Previous parameter start' },
  { '[F', 'goto_previous_end', '@function.outer', 'Previous function end' },
  { '[C', 'goto_previous_end', '@class.outer', 'Previous class end' },
  { '[A', 'goto_previous_end', '@parameter.inner', 'Previous parameter end' },
}

local modes = { 'n', 'x', 'o' }
for _, move in ipairs(moves) do
  local key, method, query, desc = unpack(move)
  local function jump()
    require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
  end

  if key == ']c' or key == '[c' then
    -- Native diff motions must work in every split, including operator-pending mode.
    local plug = '<Plug>(aidan-' .. method .. '-class)'
    vim.keymap.set(modes, plug, jump, { desc = desc })
    vim.keymap.set(modes, key, function()
      return vim.wo.diff and key or plug
    end, { expr = true, desc = desc })
  else
    vim.keymap.set(modes, key, jump, { desc = desc })
  end
end
