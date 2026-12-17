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
  home.shellAliases.cd = "z";

  home.username = "aidan";
  home.stateVersion = "26.11"; # Please read the comment before changing.

  xdg.enable = true;
  fonts.fontconfig.enable = true;
  programs.man.generateCaches = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin false;

  home.packages = with pkgs; [
    maple-mono.truetype
    monaspace.frozen
    geist-font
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

  # Live links, so edits apply without a rebuild and vim.pack updates its lockfile in place.
  home.file = {
    ".config/doom".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/doom";
    ".config/nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nvim";
    ".config/mise/conf.d/dotfiles.toml".source = ../mise/dotfiles.toml;
  };

  # See themes/palettes.nix for the available terminal themes.
  my.theme = "catppuccin-mocha";

  imports = [
    ./themes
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
