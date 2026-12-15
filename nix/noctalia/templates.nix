{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (import ./palette.nix { inherit lib; }) color palette syntaxPalette;
  tmuxName =
    name:
    if name == "base" then
      "bg"
    else if name == "text" then
      "fg"
    else
      lib.replaceStrings [ "overlay" "surface" "subtext" ] [ "overlay_" "surface_" "subtext_" ] name;
  template = name: output: content: {
    input_path = "${pkgs.writeText "noctalia-${name}" content}";
    output_path = "${config.xdg.configHome}/${output}";
  };
  reloadEditors = pkgs.writeShellScript "noctalia-reload-emacs" ''
    status=0
    for server in server notes; do
      [ -S "''${XDG_RUNTIME_DIR:-/tmp}/emacs/$server" ] || continue
      if ! emacsclient -s "$server" -e '(my/apply-noctalia-palette)' >/dev/null; then
        echo "Noctalia could not refresh Emacs ($server)" >&2
        status=1
      fi
    done
    exit "$status"
  '';
  tmuxTheme = "${config.xdg.configHome}/tmux/themes/noctalia.conf";
  reloadTmux = pkgs.writeShellScript "noctalia-reload-tmux" ''
    if tmux has-session 2>/dev/null; then
      tmux source-file "${tmuxTheme}" &&
        tmux source-file "${pkgs.tmuxPlugins.catppuccin}/share/tmux-plugins/catppuccin/catppuccin_tmux.conf"
    fi
  '';
in
{
  # The stock Ghostty apply hook edits the main config. Only run its reload step.
  ghostty_palette = {
    input_path = "/usr/share/noctalia/assets/templates/ghostty/ghostty";
    output_path = "${config.xdg.configHome}/ghostty/themes/noctalia";
    post_hook = "bash /usr/share/noctalia/assets/templates/ghostty/reload.sh";
  };
  terminal_palette = template "palette.json" "noctalia/generated/terminal.json" (
    builtins.toJSON palette
  );
  # Neovim and Emacs feed this to Catppuccin. tmux, Zellij and other UI keep
  # the shared palette, so their accent stays the wallpaper's primary colour.
  syntax_palette =
    template "syntax.json" "noctalia/generated/syntax.json" (
      # accent is the wallpaper's primary colour, for UI such as the statusline.
      builtins.toJSON (syntaxPalette // { accent = color "primary"; })
    )
    // {
      post_hook = toString reloadEditors;
    };
  tmux_palette =
    template "tmux.conf" "tmux/themes/noctalia.conf" (
      lib.concatStringsSep "\n" (
        lib.mapAttrsToList (name: value: ''set -g @thm_${tmuxName name} "${value}"'') palette
      )
      + "\n"
    )
    // {
      post_hook = toString reloadTmux;
    };
  zellij_palette = template "zellij.kdl" "zellij/themes/noctalia.kdl" ''
    themes {
        noctalia {
            fg "${palette.text}"
            bg "${palette.base}"
            black "${palette.crust}"
            red "${palette.red}"
            green "${palette.green}"
            yellow "${palette.yellow}"
            blue "${palette.blue}"
            magenta "${palette.mauve}"
            cyan "${palette.teal}"
            white "${palette.subtext1}"
            orange "${palette.pink}"
        }
    }
  '';
  obsidian_personal = {
    output_path = "${config.home.sessionVariables.OBSIDIAN_VAULT}/.obsidian/snippets/noctalia.css";
    input_path = "${pkgs.writeText "noctalia-obsidian.css" ''
      /* Preserve the vault's layout, typography and semantic colours. */
      body.theme-{{mode}} {
        --background-primary: ${palette.base};
        --background-primary-alt: ${palette.mantle};
        --background-secondary: ${palette.surface0};
        --background-secondary-alt: ${palette.surface1};
        --background-modifier-border: ${palette.surface2};
        --text-normal: ${palette.text};
        --text-muted: ${palette.subtext0};
        --text-faint: ${palette.overlay0};
        --text-accent: ${palette.mauve};
        --link-color: ${palette.mauve};
        --link-external-color: ${palette.pink};
        --interactive-accent: ${palette.mauve};
        --text-on-accent: ${color "on_primary"};
        --text-selection: ${color "terminal_selection_bg"};
        --code-background: ${palette.surface0};
        --h1-color: ${palette.mauve};
        --h2-color: ${palette.lavender};
        --h3-color: ${palette.pink};
      }
    ''}";
  };
  zed_palette = template "zed.json" "zed/themes/noctalia.json" (
    builtins.toJSON {
      name = "Noctalia";
      author = "Noctalia";
      themes = [
        {
          name = "Noctalia";
          appearance = "{{mode}}";
          style = {
            background = palette.base;
            "editor.background" = palette.base;
            "editor.foreground" = palette.text;
            "editor.gutter.background" = palette.base;
            "editor.active_line.background" = palette.mantle;
            "panel.background" = palette.surface0;
            "surface.background" = palette.surface0;
            "elevated_surface.background" = palette.surface1;
            "tab.active_background" = palette.base;
            "tab.inactive_background" = palette.mantle;
            "tab_bar.background" = palette.mantle;
            "title_bar.background" = palette.surface0;
            "status_bar.background" = palette.surface0;
            "terminal.background" = palette.base;
            "terminal.foreground" = palette.text;
            "text" = palette.text;
            "text.muted" = palette.subtext0;
            "text.accent" = palette.mauve;
            "border" = palette.surface2;
            "border.focused" = palette.mauve;
            "element.selected" = color "terminal_selection_bg";
            "element.hover" = palette.surface1;
            syntax =
              let
                c = color: { inherit color; };
              in
              with syntaxPalette;
              {
                keyword = c mauve;
                function = c blue;
                "function.builtin" = c peach;
                constructor = c sapphire;
                string = c green;
                "string.escape" = c pink;
                "string.regex" = c pink;
                "string.special" = c pink;
                "string.special.symbol" = c flamingo;
                type = c yellow;
                enum = c yellow;
                constant = c peach;
                number = c peach;
                boolean = c peach;
                operator = c sky;
                property = c lavender;
                attribute = c yellow;
                variable = c text;
                "variable.special" = c red;
                "variable.parameter" = c maroon;
                label = c sapphire;
                tag = c mauve;
                namespace = c lavender;
                preproc = c pink;
                embedded = c text;
                punctuation = c overlay2;
                "punctuation.bracket" = c overlay2;
                "punctuation.delimiter" = c overlay2;
                "punctuation.special" = c sky;
                "punctuation.list_marker" = c teal;
                title = c blue // {
                  font_weight = 700;
                };
                link_text = c blue;
                link_uri = c sapphire;
                emphasis = c red // {
                  font_style = "italic";
                };
                "emphasis.strong" = c red // {
                  font_weight = 700;
                };
                comment = c overlay1 // {
                  font_style = "italic";
                };
                "comment.doc" = c overlay2 // {
                  font_style = "italic";
                };
              };
          };
        }
      ];
    }
  );
}
