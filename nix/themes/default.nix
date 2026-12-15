{
  config,
  lib,
  pkgs,
  ...
}:
let
  themes = import ./palettes.nix;
  theme = themes.${config.my.theme};
  inherit (theme) colors mode;
  inherit (colors)
    bg
    fg
    surface
    selection
    muted
    red
    green
    yellow
    blue
    magenta
    cyan
    orange
    ;
  hues = [
    red
    green
    yellow
    blue
    magenta
    cyan
  ];
  ansi = [
    selection
  ]
  ++ hues
  ++ [
    fg
    muted
  ]
  ++ hues
  ++ [ fg ];
  indexed = lib.imap0 (i: color: "${toString i}=${color}") ansi;
  superfileDir =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${config.home.homeDirectory}/Library/Application Support/superfile"
    else
      "${config.xdg.configHome}/superfile";
in
{
  options.my.theme = lib.mkOption {
    type = lib.types.enum (lib.attrNames themes);
    description = "Terminal and editor colour scheme.";
  };

  config = {
    programs.kitty.settings = {
      foreground = fg;
      background = bg;
      cursor = fg;
      cursor_text_color = bg;
      selection_foreground = fg;
      selection_background = selection;
      url_color = cyan;
      active_border_color = blue;
      inactive_border_color = muted;
      bell_border_color = yellow;
      active_tab_foreground = bg;
      active_tab_background = magenta;
      inactive_tab_foreground = fg;
      inactive_tab_background = surface;
    }
    // builtins.listToAttrs (lib.imap0 (i: lib.nameValuePair "color${toString i}") ansi);

    programs.ghostty.settings = {
      foreground = fg;
      background = bg;
      cursor-color = fg;
      cursor-text = bg;
      selection-foreground = fg;
      selection-background = selection;
      palette = indexed;
    };

    programs.tmux.extraConfig = ''
      set -g status-style "bg=${surface},fg=${fg}"
      set -g window-status-current-style "bg=${magenta},fg=${bg},bold"
      set -g pane-border-style "fg=${selection}"
      set -g pane-active-border-style "fg=${blue}"
      set -g message-style "bg=${selection},fg=${fg}"
      set -g mode-style "bg=${selection},fg=${fg}"
    '';
    programs.zellij.settings = {
      theme = "dotfiles";
      themes.dotfiles = {
        inherit
          bg
          fg
          red
          green
          yellow
          blue
          magenta
          cyan
          orange
          ;
        black = surface;
        white = fg;
      };
    };

    # Herdr merges its mutable config, including overrides left by Noctalia.
    programs.herdr.settings.theme = {
      name = "terminal";
      custom = {
        inherit
          red
          green
          yellow
          blue
          ;
        accent = blue;
        panel_bg = bg;
        sidebar_bg = bg;
        active_row_bg = surface;
        selection_bg = selection;
        surface0 = surface;
        surface1 = selection;
        surface_dim = bg;
        overlay0 = muted;
        overlay1 = fg;
        text = fg;
        subtext0 = fg;
        mauve = magenta;
        teal = cyan;
        peach = orange;
      };
    };

    programs.fish.interactiveShellInit = ''
      set -g fish_color_command blue
      set -g fish_color_keyword magenta
      set -g fish_color_quote green
      set -g fish_color_error red
      set -g fish_color_comment brblack
      set -g fish_color_autosuggestion brblack
      set -g fish_color_selection --background=black
    '';
    programs.nushell.settings.color_config = {
      header = green;
      separator = muted;
      shape_external = blue;
      shape_internalcall = blue;
      shape_string = green;
      shape_flag = cyan;
      shape_int = orange;
      shape_operator = magenta;
      hints = muted;
    };
    home.sessionVariables.FZF_DEFAULT_OPTS = "--color=bg+:${selection},fg+:${fg},hl:${blue},hl+:${blue},pointer:${magenta},prompt:${cyan},info:${muted}";

    home.shellAliases = {
      fastfetch = "fastfetch --color-keys blue --color-title magenta --color-separator cyan";
      claude = "claude --settings ${
        pkgs.writeText "claude-theme.json" (builtins.toJSON { theme = "${mode}-ansi"; })
      }";
      codex = "codex -c tui.theme=dotfiles";
    };
    home.file.".codex/themes/dotfiles.tmTheme".text = lib.generators.toPlist { escape = true; } {
      name = "Dotfiles";
      settings = [
        {
          settings = {
            background = bg;
            foreground = fg;
            inherit selection;
          };
        }
      ]
      ++
        lib.mapAttrsToList
          (scope: foreground: {
            inherit scope;
            settings = { inherit foreground; };
          })
          {
            comment = muted;
            keyword = magenta;
            string = green;
            constant = orange;
            "entity.name.function" = blue;
            "entity.name.type" = yellow;
            "support.function" = cyan;
            invalid = red;
          };
    };
    xdg.configFile = {
      "theme/nvim.lua".text = ''
        return { name = "${theme.scheme}", mode = "${mode}", path = "${
          pkgs.vimPlugins.${theme.plugin}.src
        }" }
      '';
      "theme/dotfiles-theme.el".text = import ./doom.nix colors;
      "zed/themes/dotfiles.json".text = builtins.toJSON (
        import ./zed.nix {
          inherit
            lib
            colors
            mode
            ansi
            ;
        }
      );
    };
    home.file.".vim/after/plugin/theme.vim".text = ''
      set background=${mode}
      set notermguicolors
    '';

    # Keep the apps' other writable preferences outside the store.
    home.activation.lazysqlTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "toml";
        empty = "{}";
        path = "${config.xdg.configHome}/lazysql/config.toml";
        mode = "600";
        jqOperation = "$dynamic * $static";
        staticSettings = (pkgs.formats.toml { }).generate "lazysql-theme.toml" {
          theme.Colors = {
            PrimitiveBackground = bg;
            ContrastBackground = surface;
            MoreContrastBackground = selection;
            PrimaryText = fg;
            SecondaryText = blue;
            ContrastSecondaryText = bg;
            TertiaryText = cyan;
            InverseText = muted;
            Border = muted;
            Title = magenta;
            Error = red;
            SQLKeyword = magenta;
            SQLString = green;
            SQLNumber = orange;
            SQLComment = muted;
            SQLFunction = blue;
            SQLType = yellow;
          };
        };
      }
    );

    home.activation.terminalTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      # Superfile owns this file and populates it on first launch.
      file="${superfileDir}/config.toml"
      if [ ! -e "$file" ] && [ ! -L "$file" ]; then
        run ${pkgs.coreutils}/bin/install -Dm600 "${pkgs.superfile.src}/src/superfile_config/config.toml" "$file"
      fi
      if [ -f "$file" ] && [ ! -L "$file" ]; then
        run ${pkgs.gnused}/bin/sed -i -E 's/^(theme[[:space:]]*=[[:space:]]*)"[^"]*"/\1"${theme.superfile}"/' "$file"
      fi
      for client in /usr/bin/emacsclient "$HOME/.nix-profile/bin/emacsclient" /opt/homebrew/bin/emacsclient; do
        [ -x "$client" ] || continue
        for server in server notes; do
          [ -S "''${XDG_RUNTIME_DIR:-/tmp}/emacs/$server" ] || continue
          run "$client" -s "$server" \
            -e '(when (fboundp (quote my/apply-editor-theme)) (my/apply-editor-theme))' >/dev/null || true
        done
        break
      done
    '';
  };
}
