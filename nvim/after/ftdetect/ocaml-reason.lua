-- Neovim already detects dune and opam files.
vim.filetype.add {
  extension = {
    mli = 'ocamlinterface',
    re = 'reason',
    rei = 'reason',
  },
}
