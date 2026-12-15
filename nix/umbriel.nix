{ config, pkgs, ... }:

let
  once = action: {
    inherit action;
    repeat = false;
  };
  scratchpadRule = name: appId: {
    match.app_id = appId;
    default_scratchpad = name;
    default_floating_size = {
      width = 0.82;
      height = 0.82;
    };
  };

  emacsClient = "emacsclient --alternate-editor=";
  openCapture = pkgs.writeShellScript "open-capture" ''
    systemctl --user start emacs-notes.service
    exec emacsclient -s notes -e "(my/capture)"
  '';

  settings = {
    # Noctalia rewrites this sibling file when the wallpaper changes.
    include.optional.files = [ "noctalia.toml" ];
    colors.shadow = "#00000040";
    general = {
      autostart = [
        "vicinae server"
        "noctalia"
        "dbus-update-activation-environment --systemd --all"
        "systemctl --user start emacs.service emacs-notes.service"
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
        layout.mode = "scrolling";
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
      border_width = 2;
      corner_radius = 8;
      blur = {
        enabled = true;
        client_requests = false;
        radius = 3;
      };
      shadow = {
        enabled = true;
        softness = 16;
        offset_y = 4;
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
      "Mod+Shift+B" = once "spawn noctalia msg bar-toggle default eDP-1";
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
      "Mod+Shift+K" = "window-move-up";
      "Mod+Shift+J" = "window-move-down";
      "Mod+Shift+L" = "column-move-right";
      "Mod+Ctrl+H" = "output-focus-left";
      "Mod+Ctrl+K" = "output-focus-up";
      "Mod+Ctrl+J" = "output-focus-down";
      "Mod+Ctrl+L" = "output-focus-right";
      "Mod+Ctrl+Shift+H" = "window-move-to-output-left";
      "Mod+Ctrl+Shift+K" = "window-move-to-output-up";
      "Mod+Ctrl+Shift+J" = "window-move-to-output-down";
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
      "Mod+Alt+T" = once "layout-toggle-split";
      "Mod+Minus" = "window-modify-primary-extent -0.02";
      "Mod+Equal" = "window-modify-primary-extent +0.02";
      "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02";
      "Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02";
      Print = once "spawn noctalia msg screenshot-region";
      "Shift+Print" = once "spawn noctalia msg screenshot-fullscreen";
      "Ctrl+Print" = once "spawn noctalia msg screenshot-annotate";
      "Mod+Escape" = once "spawn noctalia msg session lock";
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
      "Mod+BackSpace" = once "scratchpad-toggle terminal";
      "Mod+Shift+N" =
        once "spawn ${emacsClient} -cn ${config.home.homeDirectory}/obsidian/personal/Inbox.md";
      "Mod+Alt+N" = once "spawn xdg-open obsidian://daily?vault=personal";
      "Mod+Ctrl+N" = once "spawn obsidian";
      "Mod+D" = once "scratchpad-toggle discord";
      "Mod+N" = once "scratchpad-toggle notes";
      "Mod+M" = once "scratchpad-toggle music";
    };
    layout = {
      mode = "dwindle";
      gap = 6;
      # Add 4px at the screen edges for a 10px outer gap.
      struts = {
        top = 4;
        bottom = 4;
        left = 4;
        right = 4;
      };
      extent_presets = [
        0.333
        0.4
        0.5
        0.6
        0.667
        1.0
      ];
      scrolling = {
        default_extent_fraction = 0.5;
      };
    };
    window_rule = [
      {
        match.is_floating = false;
        shadow = false;
      }
      {
        match.is_dialog = true;
        default_floating = true;
      }
      {
        match.title = "^(Open File|Open Files|Save As|Select Folder|Choose File|Authentication Required|Authenticate)$";
        default_floating = true;
      }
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
          title = "^Picture[ -]in[ -][Pp]icture$";
        };
        default_floating = true;
        default_focused = false;
        default_maximize = false;
        default_floating_size_px = {
          width = 480;
          height = 270;
        };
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
        block_capture = true;
        default_floating = true;
        default_position = {
          x = 0;
          y = 0;
          anchor = "bottom_right";
        };
        default_focused = false;
        default_pinned = true;
      }
      (scratchpadRule "music" "^[Ss]potify$")
      (scratchpadRule "discord" "^([Dd]iscord|vesktop)$")
      {
        match.app_id = "^emacs-notes$";
        default_scratchpad = "notes";
        default_floating_size_px = {
          width = 680;
          height = 280;
        };
      }
      (
        (scratchpadRule "terminal" "^kitty-dropdown$")
        // {
          default_position = {
            anchor = "top";
            x = 0;
            y = 10;
          };
        }
      )
    ];
    layer_rule = [
      {
        match.namespace = "^noctalia-notification$";
        block_capture = true;
      }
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
        name = "terminal";
        spawn_when_empty = "kitty --class kitty-dropdown";
      }
      {
        name = "notes";
        hide_when_empty = true;
        spawn_when_empty = "${openCapture}";
      }
      {
        name = "discord";
        spawn_when_empty = "vesktop";
      }
      {
        name = "music";
        spawn_when_empty = "spotify --enable-features=UseOzonePlatform --ozone-platform=wayland";
      }
    ];
  };

  toml = pkgs.formats.toml { };
in
{
  # User entries take priority over the distribution's standalone Emacs launcher.
  xdg.dataFile."applications/emacs.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Emacs
    Icon=emacs
    Exec=${emacsClient} --create-frame --no-wait %F
    Categories=Development;TextEditor;
    StartupWMClass=Emacs
  '';

  systemd.user.services.emacs-notes = {
    Unit.Description = "Emacs daemon for quick notes capture";
    Service = {
      Type = "notify";
      # x-resource-name becomes the Wayland app id of frames this daemon makes.
      ExecStart = "/usr/bin/emacs --fg-daemon=notes --eval \"(setq x-resource-name \\\"emacs-notes\\\")\"";
      SuccessExitStatus = 15;
      Restart = "on-failure";
    };
  };

  xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" settings;
}
