{
  config,
  machine,
  pkgs,
  lib,
  ...
}:

let
  inherit (import ./workspaces.nix) autostart directions numbers;
  workspaceKeys = lib.mergeAttrsList (
    map (n: {
      "Mod+${n}" = "workspace-switch --index ${n}";
      "Mod+Shift+${n}" = "window-move-to-workspace --index ${n}";
    }) numbers
  );
  directionKeys = lib.concatMapAttrs (
    key: dir:
    let
      k = lib.toUpper key;
    in
    {
      "Mod+${k}" = "window-focus-${dir}";
      "Mod+Shift+${k}" =
        if dir == "left" || dir == "right" then "column-move-${dir}" else "window-move-${dir}";
      "Mod+Ctrl+${k}" = "output-focus-${dir}";
      "Mod+Ctrl+Shift+${k}" = "window-move-to-output-${dir}";
    }
  ) directions;
  once = action: {
    inherit action;
    repeat = false;
  };
  scratchpadRule = name: appId: {
    match.app_id = appId;
    default_scratchpad = name;
    default_floating_size = {
      width = 0.9;
      height = 0.9;
    };
  };

  emacsClient = "emacsclient --alternate-editor=";
  openCapture = pkgs.writeShellScript "open-capture" ''
    systemctl --user start emacs-notes.service
    exec emacsclient -s notes -e "(my/capture)"
  '';

  toggleWallpaper = pkgs.writeShellScript "toggle-wallpaper" ''
    case "$(noctalia msg config-get wallpaper.automation.enabled)" in
      true) exec noctalia msg config-set wallpaper.automation.enabled false ;;
      false) exec noctalia msg config-set wallpaper.automation.enabled true ;;
    esac
  '';

  settings = {
    # Noctalia rewrites this sibling file when the wallpaper changes.
    include.optional.files = [ "noctalia.toml" ];
    colors.shadow = "#00000040";
    general = {
      autostart = autostart ++ [ "systemctl --user start emacs.service emacs-notes.service" ];
      show_cheatsheet = false;
    };
    output = machine.umbrielOutputs;
    appearance = {
      border_width = if machine.laptop then 2 else 1;
      corner_radius = if machine.laptop then 10 else 8;
      blur = {
        enabled = true;
        client_requests = false;
        radius = if machine.laptop then 8 else 6;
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
      focus = {
        follows_mouse = "sloppy";
      };
    }
    // lib.optionalAttrs machine.laptop {
      touchpad = {
        tap = true;
        natural_scroll = true;
        left_handed = false;
        scroll_factor = 0.5;
      };
    };
    keybinds =
      workspaceKeys
      // directionKeys
      // lib.optionalAttrs machine.laptop {
        "Mod+Shift+W" = once "spawn noctalia msg wallpaper-next";
        "Mod+Ctrl+W" = once "spawn ${toggleWallpaper}";
      }
      // {
        "Mod+T" = once "spawn kitty";
        "Mod+Shift+B" = once "spawn noctalia msg bar-toggle default ${machine.primary}";
        "Mod+B" = once "spawn zen-browser";
        "Mod+E" = once "spawn luciole";
        "Mod+Space" = once "spawn noctalia msg panel-toggle launcher";
        "Mod+X" = once "spawn ${emacsClient} --create-frame --no-wait";
        "Mod+Q" = once "window-close";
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
        "Mod+F1" = "window-focus-next";
        "Mod+V" = once "window-toggle-floating";
        "Mod+P" = once "window-toggle-pinned";
        "Mod+F" = once "window-toggle-maximize";
        "Mod+Ctrl+F" = once "window-toggle-maximize-to-edges";
        "Mod+Shift+F" = once "window-toggle-fullscreen";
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
        "Mod+W" = once "column-toggle-tabbed";
        "Mod+Alt+Right" = "column-focus-tab-next";
        "Mod+Alt+Left" = "column-focus-tab-previous";
        "Mod+WheelUp" = "window-focus-left";
        "Mod+WheelDown" = "window-focus-right";
        "Mod+O" = once "overview-toggle";
        "Mod+Shift+P" = once "dpms-off";
        "Mod+Shift+Return" = once "window-move-to-scratchpad scratch";
        "Mod+Return" = "scratchpad-toggle scratch";
        "Mod+Ctrl+Return" = once "window-restore-from-scratchpad scratch";
        "Mod+Tab" = "scratchpad-focus-next scratch";
        "Mod+BackSpace" = once "scratchpad-toggle terminal";
        "Mod+Shift+N" =
          once "spawn ${emacsClient} -cn ${config.home.sessionVariables.OBSIDIAN_VAULT}/Inbox.md";
        "Mod+Alt+N" =
          once "spawn xdg-open obsidian://daily?vault=${baseNameOf config.home.sessionVariables.OBSIDIAN_VAULT}";
        "Mod+Ctrl+N" = once "spawn obsidian";
        "Mod+D" = once "scratchpad-toggle discord";
        "Mod+N" = once "scratchpad-toggle notes";
        "Mod+M" = once "scratchpad-toggle music";
      };
    layout = {
      mode = "dwindle";
      # Tighter on the laptop screen. Struts add to the gap at the screen edges,
      # giving a 12px outer gap on the desktop and 8px on the laptop.
      gap = if machine.laptop then 6 else 8;
      struts =
        let
          s = if machine.laptop then 2 else 4;
        in
        {
          top = s;
          bottom = s;
          left = s;
          right = s;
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
    hot_corners.top_left.enabled = false;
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
        spawn_when_empty = "spotify";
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
    MimeType=text/english;text/plain;text/x-makefile;text/x-c++hdr;text/x-c++src;text/x-chdr;text/x-csrc;text/x-java;text/x-moc;text/x-pascal;text/x-tcl;text/x-tex;application/x-shellscript;text/x-c;text/x-c++;
    StartupWMClass=Emacs
  '';

  # Hide the distribution's "Emacs (Client)" entry; its "New Instance" action starts a standalone Emacs.
  xdg.dataFile."applications/emacsclient.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Emacs (Client)
    Hidden=true
  '';

  # Typing `emacs` opens a frame on the daemon; use `command emacs` for the real binary.
  home.shellAliases = {
    emacs = "${emacsClient} --create-frame --no-wait";
    et = "${emacsClient} --tty";
  };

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

  # Read by /usr/bin/spotify, so the launcher and the scratchpad both get native Wayland.
  xdg.configFile."spotify-flags.conf".text = ''
    --ozone-platform=wayland
  '';

  xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" settings;
}
