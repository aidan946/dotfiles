local function check_executable(exe)
  if vim.fn.executable(exe) == 1 then
    vim.health.ok(exe)
  else
    vim.health.warn(exe .. ' is missing from PATH')
  end
end

local function check()
  vim.health.start 'Neovim'
  vim.health.info('Version ' .. tostring(vim.version()))
  vim.health.info(vim.inspect(vim.uv.os_uname()))
  for _, exe in ipairs { 'git', 'make', 'unzip', 'rg' } do
    check_executable(exe)
  end

  vim.health.start 'Tree-sitter parser installation'
  for _, exe in ipairs { 'tree-sitter', 'curl', 'tar' } do
    check_executable(exe)
  end
  if vim.fn.executable 'cc' + vim.fn.executable 'gcc' + vim.fn.executable 'clang' == 0 then
    vim.health.warn 'No C compiler found on PATH'
  else
    vim.health.ok 'C compiler available'
  end

  vim.health.start 'Enabled language servers'
  for _, config in ipairs(vim.lsp.get_configs { enabled = true }) do
    if type(config.cmd) == 'table' then
      check_executable(config.cmd[1])
    elseif config.name == 'eslint' then
      -- nvim-lspconfig also looks for a project-local executable.
      check_executable 'vscode-eslint-language-server'
    else
      vim.health.info(config.name .. ' resolves its command dynamically')
    end
  end

  vim.health.start 'Formatters'
  for _, formatter in ipairs(require('conform').list_all_formatters()) do
    if formatter.available then
      vim.health.ok(formatter.name)
    else
      vim.health.warn(formatter.name .. ': ' .. (formatter.available_msg or 'unavailable'))
    end
  end
end

return { check = check }
