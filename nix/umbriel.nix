{ pkgs, ... }:

let
  c = import ./colors.nix;
  hex = name: alpha: "#${c.${name}}${alpha}";

  settings = {
    general = {
      autostart = [
        "vicinae server"
        "noctalia"
        "dbus-update-activation-environment --systemd --all"
        "wl-paste --type text --watch cliphist store"
      ];
      show_cheatsheet = false;
    };
    output = {
      DP-2 = {
        mode = "1920x1080@239.761";
        position = [
          3440
          360
        ];
        scale = 1.0;
        vrr = "disabled";
        tearing = true;
        workspaces = 9;
        workspace_axis = "horizontal";
      };
      DP-3 = {
        mode = "3440x1440@144";
        position = [
          0
          0
        ];
        scale = 1.0;
        vrr = "disabled";
        tearing = true;
        focus_at_startup = true;
        workspaces = 9;
        workspace_axis = "horizontal";
      };
      eDP-1 = {
        workspaces = 9;
        workspace_axis = "horizontal";
        scale = 1.25;
      };
    };
    appearance = {
      blur = {
        enabled = false;
      };
      shadow = {
        enabled = false;
      };
    };
    animation = {
      workspaces = {
        style = "slide";
        # spring:<damping>,<stiffness> — higher stiffness settles faster (docs example uses 800)
        curve = "spring:1,1200";
      };
    };
    input = {
      keyboard = {
        numlock_toggle = true;
        repeat_rate = 40;
        repeat_delay = 200;
        options = "caps:escape";
      };
      mouse = {
        accel_profile = "flat";
      };
      touchpad = {
        tap = true;
        natural_scroll = true;
        left_handed = false;
        scroll_factor = 0.5;
      };
      focus = {
        follows_mouse = "sloppy";
      };
    };
    keybinds = {
      "Mod+T" = {
        action = "spawn kitty";
        repeat = false;
      };
      "Mod+B" = {
        action = "spawn zen-browser";
        repeat = false;
      };
      "Mod+E" = {
        action = "spawn luciole";
        repeat = false;
      };
      "Mod+Space" = {
        action = "spawn vicinae toggle";
        repeat = false;
      };
      "Mod+Q" = {
        action = "window-close";
        repeat = false;
      };
      "Mod+Shift+Escape" = {
        action = "shortcuts-inhibit-toggle";
        allow_when_inhibited = true;
        repeat = false;
      };
      XF86AudioRaiseVolume = {
        action = "spawn noctalia msg volume-up";
        allow_when_locked = true;
      };
      XF86AudioLowerVolume = {
        action = "spawn noctalia msg volume-down";
        allow_when_locked = true;
      };
      XF86AudioMute = {
        action = "spawn noctalia msg volume-mute";
        allow_when_locked = true;
        repeat = false;
      };
      XF86AudioPlay = {
        action = "spawn noctalia msg media toggle";
        allow_when_locked = true;
        repeat = false;
      };
      XF86AudioNext = {
        action = "spawn noctalia msg media next";
        allow_when_locked = true;
      };
      XF86AudioPrev = {
        action = "spawn noctalia msg media previous";
        allow_when_locked = true;
      };
      XF86MonBrightnessUp = {
        action = "spawn noctalia msg brightness-up";
        allow_when_locked = true;
      };
      XF86MonBrightnessDown = {
        action = "spawn noctalia msg brightness-down";
        allow_when_locked = true;
      };
      "Mod+H" = "window-focus-left";
      "Mod+J" = "window-focus-down";
      "Mod+K" = "window-focus-up";
      "Mod+L" = "window-focus-right";
      "Mod+Shift+H" = "column-move-left";
      "Mod+Shift+K" = "window-move-down";
      "Mod+Shift+J" = "window-move-up";
      "Mod+Shift+L" = "column-move-right";
      "Mod+Ctrl+H" = "output-focus-left";
      "Mod+Ctrl+K" = "output-focus-up";
      "Mod+Ctrl+J" = "output-focus-down";
      "Mod+Ctrl+L" = "output-focus-right";
      "Mod+Ctrl+Shift+H" = "window-move-to-output-left";
      "Mod+Ctrl+Shift+K" = "window-move-to-output-down";
      "Mod+Ctrl+Shift+J" = "window-move-to-output-up";
      "Mod+Ctrl+Shift+L" = "window-move-to-output-right";
      "Mod+F1" = "window-focus-next";
      "Mod+V" = {
        action = "window-toggle-floating";
        repeat = false;
      };
      "Mod+P" = {
        action = "window-toggle-pinned";
        repeat = false;
      };
      "Mod+F" = {
        action = "window-toggle-maximize";
        repeat = false;
      };
      "Mod+Ctrl+F" = {
        action = "window-toggle-maximize-to-edges";
        repeat = false;
      };
      "Mod+Shift+F" = {
        action = "window-toggle-fullscreen";
        repeat = false;
      };
      "Mod+R" = "window-cycle-primary-extent";
      "Mod+Shift+R" = "window-cycle-primary-extent-back";
      "Mod+Comma" = "window-consume-left";
      "Mod+Period" = "window-consume-right";
      "Mod+Ctrl+Comma" = "window-consume-from-left";
      "Mod+Ctrl+Period" = "window-consume-from-right";
      "Mod+W" = {
        action = "column-toggle-tabbed";
        repeat = false;
      };
      "Mod+Alt+Right" = "column-focus-tab-next";
      "Mod+Alt+Left" = "column-focus-tab-previous";
      "Mod+WheelUp" = "window-focus-left";
      "Mod+WheelDown" = "window-focus-right";
      "Mod+O" = {
        action = "overview-toggle";
        repeat = false;
      };
      "Mod+Shift+P" = {
        action = "dpms-off";
        repeat = false;
      };
      "Mod+1" = "workspace-switch --index 1";
      "Mod+2" = "workspace-switch --index 2";
      "Mod+3" = "workspace-switch --index 3";
      "Mod+4" = "workspace-switch --index 4";
      "Mod+5" = "workspace-switch --index 5";
      "Mod+6" = "workspace-switch --index 6";
      "Mod+7" = "workspace-switch --index 7";
      "Mod+8" = "workspace-switch --index 8";
      "Mod+9" = "workspace-switch --index 9";
      "Mod+Shift+1" = "window-move-to-workspace --index 1";
      "Mod+Shift+2" = "window-move-to-workspace --index 2";
      "Mod+Shift+3" = "window-move-to-workspace --index 3";
      "Mod+Shift+4" = "window-move-to-workspace --index 4";
      "Mod+Shift+5" = "window-move-to-workspace --index 5";
      "Mod+Shift+6" = "window-move-to-workspace --index 6";
      "Mod+Shift+7" = "window-move-to-workspace --index 7";
      "Mod+Shift+8" = "window-move-to-workspace --index 8";
      "Mod+Shift+9" = "window-move-to-workspace --index 9";
      "Mod+Shift+Return" = {
        action = "window-move-to-scratchpad scratch";
        repeat = false;
      };
      "Mod+Return" = "scratchpad-toggle scratch";
      "Mod+Ctrl+Return" = {
        action = "window-restore-from-scratchpad scratch";
        repeat = false;
      };
      "Mod+Tab" = "scratchpad-focus-next scratch";
      "Mod+M" = {
        action = "scratchpad-toggle music";
        repeat = false;
      };
    };
    layout = {
      mode = "dwindle";
      extent_presets = [
        0.333
        0.5
        0.667
      ];
      scrolling = {
        default_extent_fraction = 0.5;
      };
    };
    window_rule = [
      {
        match = {
          app_id = "^dev.noctalia.Noctalia$";
        };
        default_floating = true;
        default_floating_size_px = {
          width = 1020;
          height = 900;
        };
      }
      {
        match = {
          app_id = "^dev.noctalia.UmbrielSharePicker$";
        };
        default_floating = true;
        default_floating_size_px = {
          width = 800;
          height = 600;
        };
      }
      {
        match = {
          title = "^(Picture-in-Picture|Picture in picture)$";
        };
        default_floating = true;
        default_focused = false;
        default_maximize = false;
        default_pinned = true;
        default_position = {
          x = 20;
          y = 20;
          anchor = "bottom_right";
        };
      }
      {
        match = {
          title = "^notificationtoasts_.+_desktop";
        };
        default_position = {
          x = 0;
          y = 0;
          anchor = "bottom_right";
        };
        default_focused = false;
        default_pinned = true;
      }
      {
        match = {
          app_id = "^[Ss]potify$";
        };
        default_scratchpad = "music";
        default_floating_size = {
          width = 0.9;
          height = 0.9;
        };
      }
    ];
    layer_rule = [
      {
        match = {
          namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
        };
        blur = true;
        blur_ignore_alpha = 0.5;
        blur_popups = true;
      }
      {
        match = {
          namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
        };
        blur_optimized = false;
      }
    ];
    hot_corners = {
      top_left = {
        enabled = false;
        delay_ms = 500;
        action = "overview-open";
      };
    };
    environment = {
      QT_QPA_PLATFORMTHEME = "kde";
    };
    scratchpad = [
      {
        name = "scratch";
      }
      {
        name = "music";
        spawn_when_empty = "spotify --enable-features=UseOzonePlatform --ozone-platform=wayland";
      }
    ];
  };

  colors = {
    background = hex "surface_container" "FF";
    text_primary = hex "on_surface" "FF";
    text_muted = hex "on_surface_variant" "FF";
    accent_primary = hex "primary" "FF";
    accent_secondary = hex "secondary" "FF";
    warning = hex "tertiary" "FF";
    error = hex "error" "FF";
    insert_hint = hex "tertiary" "80";
    backdrop = hex "surface_variant" "FF";

    border = {
      focused = hex "primary" "FF";
      unfocused = hex "surface_variant" "FF";
      outer = hex "surface" "FF";
    };

    overview = {
      background_tint = hex "surface" "88";
      badge = hex "primary" "FF";
      workspace_background = hex "surface" "FF";
    };

    tab_bar = {
      background = hex "surface_container" "FF";
      text = hex "on_surface_variant" "FF";
      active = hex "primary" "FF";
      active_text = hex "on_primary" "FF";
      active_unfocused = hex "surface_variant" "FF";
      active_unfocused_text = hex "on_surface" "FF";
      urgent = hex "error" "FF";
      urgent_text = hex "on_error" "FF";
    };

    title_bar = {
      background = hex "surface_container" "FF";
      background_unfocused = hex "surface" "FF";
      text = hex "on_surface" "FF";
      text_unfocused = hex "on_surface_variant" "FF";
      close = hex "error" "FF";
      close_glyph = hex "on_error" "FF";
      close_glyph_hover = hex "on_error" "FF";
      maximize = hex "primary" "FF";
      maximize_glyph = hex "on_primary" "FF";
      maximize_glyph_hover = hex "on_primary" "FF";
      minimize = hex "secondary" "FF";
      minimize_glyph = hex "on_secondary" "FF";
      minimize_glyph_hover = hex "on_secondary" "FF";
    };
  };

  scratchpadBorders = {
    match.is_scratchpad = true;
    border_color_focused = hex "tertiary" "FF";
    border_color_unfocused = hex "tertiary_container" "FF";
  };

  toml = pkgs.formats.toml { };
in
{
  xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" (
    settings
    // {
      inherit colors;
      window_rule = settings.window_rule ++ [ scratchpadBorders ];
    }
  );
}
