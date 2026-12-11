{ pkgs, lib, ... }:

{
  home.username = "aidan";
  home.stateVersion = "26.11"; # Please read the comment before changing.

  xdg.enable = true;
  fonts.fontconfig.enable = true;
  programs.man.generateCaches = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin false;

  home.packages = with pkgs; [
    maple-mono.truetype
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
    symbola

    cmake
    gnupatch
    libiconv
    libpq
    libyaml
    openssl

    fish
    nushell

    carapace
    eza
    git
    herdr
    jjui
    jujutsu
    lazysql
    lazygit
    # neovim
    starship
    superfile
    tmux
    vim
    zoxide

    opam
    pixi
    nixd
    nixfmt
    uv

    ast-grep
    fd
    fzf
    ripgrep
    tree-sitter

    shellcheck
    shfmt

    beam29Packages.expert
    eslint_d
    gopls
    kdlfmt
    lua-language-server
    ols
    ruff
    rust-analyzer
    stylua
    vscode-langservers-extracted
    vtsls
    zls

    codecrafters-cli
    exercism
    bootdev-cli
  ];

  home.file = {
    ".config/doom".source = ../doom;
    ".config/nvim/after".source = ../nvim/after;
    ".config/nvim/lua".source = ../nvim/lua;
    ".config/nvim/plugin".source = ../nvim/plugin;
    ".config/nvim/snippets".source = ../nvim/snippets;
    ".config/nvim/init.lua".source = ../nvim/init.lua;
  };

  imports = [
    ./bash.nix
    ./fish.nix
    ./ghostty.nix
    ./herdr.nix
    ./kitty.nix
    ./nushell.nix
    ./starship.nix
    ./tmux.nix
    ./zellij.nix
    ./zsh.nix
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "Aidan";
      email = "aidanstevens90@gmail.com";
      init.defaultBranch = "main";
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Aidan";
        email = "aidanstevens90@gmail.com";
      };
      ui = {
        default-command = "log";
        diff-editor = "nvim";
      };
    };
  };
}
