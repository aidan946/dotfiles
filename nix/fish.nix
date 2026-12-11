{
  programs.fish = {
    enable = true;
    shellAliases = {
      cd = "z";
      ls = "eza";
    };
    interactiveShellInit = ''
      set -g fish_greeting
      fish_add_path --global --path $HOME/.config/emacs/bin

      fish_config theme choose catppuccin-mocha --color-theme=dark

      carapace _carapace | source
      zoxide init fish | source
      mise activate fish | source
      opam env --shell fish | source
    '';
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    CARAPACE_BRIDGES = "zsh,fish,bash,inshellisense";
  };

  home.sessionPath = [
    "/opt/homebrew/opt/llvm/bin"
    "$HOME/.nix-profile/bin"
    "$HOME/.nix-profile/etc/bin"
    "$HOME/.local/bin"
    "$HOME/.config/emacs/bin"
    "$HOME/.local/share/mise/shims"
    "$HOME/.opam/default/bin"
    "$HOME/.cabal/bin"
    "$HOME/.ghcup/bin"
  ];
}
