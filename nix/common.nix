{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  fontName = "Inter";
  fontSize = config.my.uiFontSize;
  fontDescription = "${fontName} ${toString fontSize}";
  cursor = config.home.pointerCursor;

  # These applications edit their own files. Leave generated themes outside Git.
  editable =
    path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${path}";
  inir = name: {
    name = "niri/config.d/${name}";
    value.source = editable "niri/inir/config.d/${name}";
  };
in
{
  home.sessionVariables = {
    EDITOR = "nvim";
    QT_QPA_PLATFORMTHEME = " kde";
    QT_STYLE_OVERRIDE = "Darkly";
    OBSIDIAN_VAULT = "${config.home.homeDirectory}/obsidian/personal";
  };
  home.sessionPath = lib.optional pkgs.stdenv.hostPlatform.isDarwin "/opt/homebrew/opt/llvm/bin" ++ [
    "$HOME/.local/bin"
    "$HOME/.config/emacs/bin"
    "$HOME/.local/share/mise/shims"
  ];
  programs.zoxide = {
    enable = true;
    options = [
      "--cmd"
      "cd"
    ];
  };
  home.shellAliases.ls = "eza";

  home.username = "aidan";
  home.stateVersion = "26.11";

  xdg.enable = true;
  fonts.fontconfig.enable = true;
  fonts.fontconfig.defaultFonts.sansSerif = [ fontName ];
  programs.man.generateCaches = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin false;

  home.pointerCursor = lib.mkIf isLinux {
    enable = true;
    package = pkgs.phinger-cursors;
    name = "phinger-cursors-light";
    size = 24;
  };

  dconf.settings."org/gnome/desktop/interface" = lib.mkIf isLinux {
    color-scheme = "prefer-dark";
    cursor-theme = cursor.name;
    cursor-size = cursor.size;
    font-name = lib.mkIf (fontSize != null) fontDescription;
  };

  # KDE and GTK also write these files. Preserve their other settings.
  home.activation.uiFont = lib.mkIf (isLinux && fontSize != null) (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ -x /usr/bin/kwriteconfig6 ]; then
        for key in font menuFont toolBarFont; do
          run /usr/bin/kwriteconfig6 --file kdeglobals --group General --key "$key" "${fontName},${toString fontSize},-1,5,50,0,0,0,0,0"
        done
        for version in 3 4; do
          run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-font-name "${fontDescription}"
        done
      fi
    ''
  );

  # home.activation.cursorTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
  #   if [ -x /usr/bin/kwriteconfig6 ]; then
  #     run /usr/bin/kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme ${cursor.name}
  #     run /usr/bin/kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize ${toString cursor.size}
  #     for version in 3 4; do
  #       run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-cursor-theme-name ${cursor.name}
  #       run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-cursor-theme-size ${toString cursor.size}
  #     done
  #   fi
  # '';

  home.packages = with pkgs; [
    maple-mono.truetype
    commit-mono
    monaspace.frozen
    inter
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
    symbola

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

  xdg.configFile = {
    "zed/settings.json".source = editable "zed/settings.json";
    "zed/keymap.json".source = editable "zed/keymap.json";
  }
  // lib.optionalAttrs isLinux (
    {
      "niri/config.kdl".source = editable "niri/inir/config.kdl";
    }
    // builtins.listToAttrs (map inir (lib.attrNames (builtins.readDir ../niri/inir/config.d)))
  );

  home.file = {
    ".config/doom".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/doom";
    ".config/nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nvim";
    ".config/mise/conf.d/dotfiles.toml".source = ../mise/dotfiles.toml;
  };

  my.theme = "catppuccin-mocha";

  imports = [
    {
      options.my.uiFontSize = lib.mkOption {
        type = lib.types.nullOr lib.types.ints.positive;
        default = null;
        description = "UI font size in points for GNOME, KDE, and GTK on Linux.";
      };
    }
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
      user = {
        name = "Aidan";
        email = "aidanstevens90@gmail.com";
      };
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
