{
  lib,
  pkgs,
  config,
  machine,
  ...
}:

{
  home.activation.vesktopNoctaliaTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="${config.xdg.configHome}/vesktop/settings/settings.json"
    if [ ! -s "$settings" ]; then
      run mkdir -p "$(dirname "$settings")"
      run sh -c 'echo "{}" > "$1"' _ "$settings"
    fi
    if ! ${pkgs.jq}/bin/jq -e '(.enabledThemes // []) | index("noctalia.theme.css")' "$settings" >/dev/null; then
      tmp="$(mktemp)"
      ${pkgs.jq}/bin/jq '.enabledThemes = ((.enabledThemes // []) + ["noctalia.theme.css"])' "$settings" > "$tmp"
      run mv "$tmp" "$settings"
    fi
  '';

  programs.noctalia = {
    enable = true;
    package = null;
    settings = {
      config_version = 20;
      audio = {
        enable_sounds = false;
      };
      bar = {
        default = {
          center = [
            "date"
            "clock"
          ];
          end = [
            "tray"
            "notifications"
            "network"
            "bluetooth"
          ]
          ++ lib.optional machine.laptop "battery"
          ++ [
            "control-center"
            "session"
          ];
          background_opacity = 0.7;
          concave_edge_corners = false;
          margin_edge = 8;
          margin_ends = 8;
          # Default 1px leaves a visible seam under attached panels at 1.25x output scale.
          panel_overlap = 2;
          radius = 8;
          scale = 1.25;
          shadow = false;
          start = [
            "workspaces"
            "media"
          ];
          thickness = 34;
          widget_spacing = 8;
        };
      };
      brightness = {
        enable_ddcutil = true;
      };
      calendar = {
        enabled = true;
        account = {
          aidanstevens90 = {
            type = "google";
          };
        };
      };
      desktop_widgets = {
        enabled = false;
      };
      dock = {
        shadow = false;
      };
      location = {
        address = "Melbourne, Australia";
      };
      lockscreen_widgets = {
        enabled = false;
        schema_version = 2;
      };
      nightlight = {
        enabled = true;
      };
      plugins = {
        enabled = [
          "noctalia/bongocat"
        ];
      };
      shell = {
        clipboard_enabled = true;
        polkit_agent = true;
        popup_shadows = false;
        telemetry_enabled = false;
        animation.speed = 2.0;
        greeter_sync = {
          auto_sync = true;
        };
        panel = {
          shadow = false;
        };
      };
      system = {
        monitor = {
          enabled = false;
        };
      };
      theme = {
        source = "wallpaper";
        terminal_colors = "standard";
        templates = {
          user.obsidian_personal = {
            output_path = "${config.home.sessionVariables.OBSIDIAN_VAULT}/.obsidian/snippets/noctalia.css";
            input_path = "${pkgs.writeText "noctalia-obsidian.css" ''
              /* Preserve the vault's layout, typography and semantic colours. */
              body.theme-{{mode}} {
                --background-primary: {{colors.terminal_background.default.hex}};
                --background-primary-alt: {{colors.surface_container_low.default.hex}};
                --background-secondary: {{colors.surface_container.default.hex}};
                --background-secondary-alt: {{colors.surface_container_high.default.hex}};
                --background-modifier-border: {{colors.surface_container_highest.default.hex}};
                --text-normal: {{colors.terminal_foreground.default.hex}};
                --text-muted: {{colors.on_surface_variant.default.hex}};
                --text-faint: {{colors.outline.default.hex}};
                --text-accent: {{colors.primary.default.hex}};
                --link-color: {{colors.primary.default.hex}};
                --link-external-color: {{colors.tertiary.default.hex}};
                --interactive-accent: {{colors.primary.default.hex}};
                --text-on-accent: {{colors.on_primary.default.hex}};
                --text-selection: {{colors.terminal_selection_bg.default.hex}};
                --code-background: {{colors.surface_container.default.hex}};
                --h1-color: {{colors.primary.default.hex}};
                --h2-color: {{colors.secondary.default.hex}};
                --h3-color: {{colors.tertiary.default.hex}};
              }
            ''}";
          };
          builtin_ids = [
            "gtk3"
            "gtk4"
            "hyprland"
            "kcolorscheme"
            "luciole"
            "mango"
            "niri"
            "qt"
            "umbriel"
          ];
          community_ids = [
            "discord"
            "heroiclauncher"
            "prismlauncher"
            "qbittorrent"
            "herdr-app"
            "vicinae"
          ];
        };
      };
      wallpaper = {
        directory = "${config.home.homeDirectory}/Pictures/Wallpapers";
        default.path = "${config.home.homeDirectory}/dotfiles/wallpaper/space.png";
      };
      widget = {
        clock = {
          format = "{:%-I:%M %p}";
        };
        network = {
          show_label = false;
        };
        tray = {
          drawer = true;
        };
        weather = {
          show_condition = false;
        };
        workspaces = {
          hide_when_empty = true;
        };
      };
    };
  };
}
