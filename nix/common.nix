{
  config,
  pkgs,
  lib,
  ...
}:

let
  identity = {
    name = "Aidan";
    email = "aidanstevens90@gmail.com";
  };
in
{
  home.sessionVariables = {
    EDITOR = "nvim";
    OBSIDIAN_VAULT = "${config.home.homeDirectory}/obsidian/personal";
  };
  home.sessionPath = lib.optional pkgs.stdenv.hostPlatform.isDarwin "/opt/homebrew/opt/llvm/bin" ++ [
    "$HOME/.local/bin"
    "$HOME/.config/emacs/bin"
    "$HOME/.local/share/mise/shims"
  ];
  programs.zoxide.enable = true;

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

    eza
    jjui
    lazysql
    lazygit
    superfile
    vim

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
    html-tidy

    codecrafters-cli
    exercism
    bootdev-cli
  ];

  home.file = {
    ".config/doom".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/doom";
    ".config/mise/conf.d/dotfiles.toml".source = ../mise/dotfiles.toml;
    ".config/nvim/after".source = ../nvim/after;
    ".config/nvim/lua".source = ../nvim/lua;
    ".config/nvim/plugin".source = ../nvim/plugin;
    ".config/nvim/snippets".source = ../nvim/snippets;
    ".config/nvim/init.lua".source = ../nvim/init.lua;
  };

  # Editor theme for Neovim, Doom Emacs and Zed. Change this one word, then
  # rebuild. Choices: catppuccin-mocha, catppuccin-macchiato,
  # catppuccin-frappe, catppuccin-latte, wallpaper.
  my.editorTheme = "catppuccin-mocha";

  imports = [
    ./editor-theme.nix
    ./bash.nix
    ./fish.nix
    ./ghostty.nix
    ./herdr.nix
    ./kitty.nix
    ./nushell.nix
    ./tmux.nix
    ./zellij.nix
    ./zsh.nix
  ];

  programs.git = {
    enable = true;
    settings = {
      user = identity;
      init.defaultBranch = "main";
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = identity;
      ui = {
        default-command = "log";
        diff-editor = "nvim";
      };
    };
  };
}
