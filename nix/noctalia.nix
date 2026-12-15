{
  lib,
  pkgs,
  config,
  machine,
  ...
}:

let
  userTemplates = import ./noctalia/templates.nix { inherit lib pkgs config; };
in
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
          background_opacity = 0.9;
          concave_edge_corners = false;
          margin_edge = 8;
          margin_ends = 8;
          radius = 8;
          scale = 1.25;
          shadow = false;
          start = [
            "workspaces"
          ];
          thickness = 40;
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
          "ezequiel/mango_layouts"
        ];
      };
      shell = {
        clipboard_enabled = false;
        polkit_agent = true;
        popup_shadows = false;
        telemetry_enabled = false;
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
          user = userTemplates;
          builtin_ids = [
            "gtk3"
            "gtk4"
            "hyprland"
            "kcolorscheme"
            "kitty"
            "luciole"
            "mango"
            "niri"
            "qt"
            "umbriel"
          ];
          community_ids = [
            "claude-code"
            "codex"
            "discord"
            "heroiclauncher"
            "prismlauncher"
            "fastfetch"
            "qbittorrent"
            "fzf"
            "herdr"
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
          format = "{:%l:%M %p}";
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
