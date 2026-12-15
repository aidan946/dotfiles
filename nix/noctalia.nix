{
  lib,
  pkgs,
  config,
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
            "battery"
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
        widget_order = [
          "lockscreen-login-box@eDP-1"
        ];
        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };
        widget = {
          "lockscreen-login-box@eDP-1" = {
            box_height = 196.0;
            box_width = 720.0;
            cx = 902.0001831054688;
            cy = 1107.81591796875;
            output = "eDP-1";
            placement_height = 1203.0;
            placement_width = 1804.0;
            rotation = 0.0;
            type = "login_box";
            settings = {
              background_color = "surface_container";
              background_opacity = 0.88;
              background_radius = 12.0;
              center_password_text = false;
              input_opacity = 1.0;
              input_radius = 6.0;
              layout = "regular";
              show_caps_lock = true;
              show_keyboard_layout = true;
              show_login_button = true;
              show_media = true;
              show_media_controls = true;
              show_password_reveal = true;
              show_session_buttons = true;
              show_unlock_hint = true;
              show_weather = true;
            };
          };
        };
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
        battery = {
          display_mode = "graphic";
          font_scale = 0.75;
        };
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
