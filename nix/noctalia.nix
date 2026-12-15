{
  lib,
  pkgs,
  config,
  ...
}:

let
  # Use the same roles for the Catppuccin integrations in Neovim and tmux.
  color = role: "{{colors.${role}.default.hex}}";
  palette = lib.mapAttrs (_: color) {
    base = "terminal_background";
    mantle = "surface_container_low";
    crust = "surface_container_lowest";
    surface0 = "surface_container";
    surface1 = "surface_container_high";
    surface2 = "surface_container_highest";
    overlay0 = "outline";
    overlay1 = "on_surface_variant";
    overlay2 = "secondary";
    subtext0 = "on_surface_variant";
    subtext1 = "on_surface";
    text = "terminal_foreground";
    mauve = "primary";
    lavender = "secondary";
    pink = "tertiary";
    blue = "terminal_normal_blue";
    green = "terminal_normal_green";
    yellow = "terminal_normal_yellow";
    red = "terminal_normal_red";
    teal = "terminal_normal_cyan";
    maroon = "terminal_bright_red";
    flamingo = "tertiary";
    sky = "terminal_bright_cyan";
    sapphire = "terminal_bright_blue";
    rosewater = "secondary";
    peach = "terminal_bright_yellow";
  };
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
  userTemplates = {
    # The stock Ghostty apply hook edits the main config. Only run its reload step.
    ghostty_palette = {
      input_path = "/usr/share/noctalia/assets/templates/ghostty/ghostty";
      output_path = "${config.xdg.configHome}/ghostty/themes/noctalia";
      post_hook = "bash /usr/share/noctalia/assets/templates/ghostty/reload.sh";
    };
    terminal_palette = template "palette.json" "noctalia/generated/terminal.json" (
      builtins.toJSON palette
    );
    tmux_palette =
      template "tmux.conf" "tmux/themes/noctalia.conf" (
        lib.concatStringsSep "\n" (
          lib.mapAttrsToList (name: value: ''set -g @thm_${tmuxName name} "${value}"'') palette
        )
        + "\n"
      )
      // {
        post_hook = "if tmux has-session 2>/dev/null; then tmux source-file ~/.config/tmux/themes/noctalia.conf && tmux source-file ${pkgs.tmuxPlugins.catppuccin}/share/tmux-plugins/catppuccin/catppuccin_tmux.conf; fi";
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
      output_path = "${config.home.homeDirectory}/obsidian/personal/.obsidian/snippets/noctalia.css";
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
              syntax = {
                keyword.color = palette.mauve;
                function.color = palette.blue;
                string.color = palette.green;
                type.color = palette.yellow;
                comment.color = palette.overlay0;
              };
            };
          }
        ];
      }
    );
  };
in
{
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
            "emacs"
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
        directory = "/home/aidan/dotfiles/wallpaper";
        default = {
          path = "/home/aidan/dotfiles/wallpaper/space.png";
        };
        last = {
          path = "/home/aidan/dotfiles/wallpaper/space.png";
        };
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
