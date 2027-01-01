vim.pack.add {
  'https://github.com/anomalyco/blood',
}

-- The Neovim runtime files live in editors/nvim inside the Blood repo.
local f = vim.api.nvim_get_runtime_file('editors/nvim/ftdetect/blood.lua', false)[1]
if f then
  local nvim_dir = vim.fs.dirname(vim.fs.dirname(f))
  if not vim.list_contains(vim.opt.rtp:get(), nvim_dir) then
    vim.opt.rtp:append(nvim_dir)
  end
  vim.cmd.runtime { 'ftdetect/blood.lua', bang = true }
end
