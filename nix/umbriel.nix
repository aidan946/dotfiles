{
  config,
  machine,
  pkgs,
  lib,
  ...
}:

let
  startShell = pkgs.writeShellScript "start-umbriel-shell" ''
    set -eu
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd --all
    exec systemctl --user start --no-block noctalia.service emacs.service emacs-notes.service
  '';
  style = machine.umbrielStyle;
  once = action: {
    inherit action;
    repeat = false;
  };
  ease = duration_ms: {
    inherit duration_ms;
    curve = "ease-out-cubic";
  };
  scratchpadRule = name: appId: width: height: {
    match.app_id = appId;
    default_scratchpad = name;
    default_floating_size =
      if machine.laptop then
        { inherit width height; }
      else
        {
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

  saveWallpaper = pkgs.writeShellScript "save-wallpaper" ''
    set -eu
    file=$(noctalia msg wallpaper-get ${machine.primary})
    [ -f "$file" ] || exit 1
    dir=${lib.escapeShellArg "${config.my.wallpaperDirectory}/Favourites"}
    mkdir -p "$dir"
    target="$dir/$(basename "$file")"
    if [ ! -e "$target" ]; then ln -s "$(realpath "$file")" "$target"; fi
    noctalia msg notification-show "Wallpaper saved" "$target"
  '';

  focusMode = pkgs.writeShellScript "toggle-focus-mode" ''
    set -eu
    state="$XDG_RUNTIME_DIR/umbriel-focus"
    exec 9>"$state.lock"
    ${pkgs.util-linux}/bin/flock -n 9 || exit 0
    restore() {
      read -r rotation dnd gap bar < "$state"
      noctalia msg config-set wallpaper.automation.enabled "$rotation" &&
      noctalia msg notification-dnd-set "$dnd" &&
      umbriel config unset layout.gap &&
      { [ "$(umbriel config get layout.gap)" = "$gap" ] || umbriel config set layout.gap "$gap"; } &&
      noctalia msg "bar-$bar" default ${machine.primary} &&
      rm -f "$state"
    }
    if [ -s "$state" ]; then
      restore
    else
      rotation=$(noctalia msg config-get wallpaper.automation.enabled)
      dnd=$(noctalia msg notification-dnd-status)
      gap=$(umbriel config get layout.gap)
      bar=$(umbriel layers --json | ${pkgs.jq}/bin/jq -er '
        if any(.[]; .namespace == "noctalia-bar-default" and .output == "${machine.primary}" and .exclusive_zone > 0)
        then "show" else "hide" end')
      echo "$rotation $dnd $gap $bar" > "$state"
      trap 'restore' ERR
      noctalia msg config-set wallpaper.automation.enabled false
      noctalia msg notification-dnd-set on
      umbriel config set layout.gap 4
      noctalia msg bar-hide default ${machine.primary}
    fi
  '';

  settings = {
    # Noctalia rewrites this sibling file when the wallpaper changes.
    include.optional.files = [ "noctalia.toml" ];
    colors.shadow = "#00000040";
    general = {
      autostart = [ "${startShell}" ];
      show_cheatsheet = false;
    };
    output = machine.umbrielOutputs;
    appearance = {
      inherit (style) border_width corner_radius;
      blur = {
        enabled = true;
        client_requests = false;
        radius = style.blur_radius;
      };
      shadow = {
        enabled = true;
        softness = style.shadow_softness;
        offset_y = style.shadow_offset_y;
      };
    };
    animation = {
      workspaces = {
        style = "slide";
      }
      // ease 220;
      windows_in = ease 160;
      windows_out = ease 120;
      scratchpad = ease 180;
      overview = ease 240;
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
        follows_mouse = "always";
      };
    }
    // lib.optionalAttrs machine.laptop {
      cursor = {
        theme = config.home.pointerCursor.name;
        size = config.home.pointerCursor.size;
      };
      touchpad = {
        tap = true;
        natural_scroll = true;
        disable_while_typing = true;
        left_handed = false;
        scroll_factor = 0.5;
      };
    };
    keybinds =
      lib.optionalAttrs machine.laptop {
        "Mod+Alt+F" = once "spawn ${focusMode}";
      }
      // {
        "Mod+Alt+Shift+W" = once "spawn ${saveWallpaper}";
        "Mod+Alt+W" = once "spawn noctalia msg panel-toggle wallpaper";
        "Mod+Ctrl+Shift+W" = once "spawn noctalia msg wallpaper-previous";
        "Mod+Shift+W" = once "spawn noctalia msg wallpaper-next";
        "Mod+Ctrl+W" = once "spawn ${toggleWallpaper}";
        "Mod+1" = "workspace-switch --index 1";
        "Mod+Shift+1" = "window-move-to-workspace --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+Shift+2" = "window-move-to-workspace --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+Shift+3" = "window-move-to-workspace --index 3";
        "Mod+4" = "workspace-switch --index 4";
        "Mod+Shift+4" = "window-move-to-workspace --index 4";
        "Mod+5" = "workspace-switch --index 5";
        "Mod+Shift+5" = "window-move-to-workspace --index 5";
        "Mod+6" = "workspace-switch --index 6";
        "Mod+Shift+6" = "window-move-to-workspace --index 6";
        "Mod+7" = "workspace-switch --index 7";
        "Mod+Shift+7" = "window-move-to-workspace --index 7";
        "Mod+8" = "workspace-switch --index 8";
        "Mod+Shift+8" = "window-move-to-workspace --index 8";
        "Mod+9" = "workspace-switch --index 9";
        "Mod+Shift+9" = "window-move-to-workspace --index 9";

        "Mod+H" = "window-focus-left";
        "Mod+Shift+H" = "column-move-left";
        "Mod+Ctrl+H" = "output-focus-left";
        "Mod+Ctrl+Shift+H" = "window-move-to-output-left";
        "Mod+J" = "window-focus-down";
        "Mod+Shift+J" = "window-move-down";
        "Mod+Ctrl+J" = "output-focus-down";
        "Mod+Ctrl+Shift+J" = "window-move-to-output-down";
        "Mod+K" = "window-focus-up";
        "Mod+Shift+K" = "window-move-up";
        "Mod+Ctrl+K" = "output-focus-up";
        "Mod+Ctrl+Shift+K" = "window-move-to-output-up";
        "Mod+L" = "window-focus-right";
        "Mod+Shift+L" = "column-move-right";
        "Mod+Ctrl+L" = "output-focus-right";
        "Mod+Ctrl+Shift+L" = "window-move-to-output-right";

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
      inherit (style) gap;
      struts = {
        top = style.strut;
        bottom = style.strut;
        left = style.strut;
        right = style.strut;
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
    window_rule =
      lib.optional machine.laptop {
        match.is_floating = true;
        corner_radius = 14;
      }
      ++ [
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
        (scratchpadRule "music" "^[Ss]potify$" 0.75 0.70)
        (scratchpadRule "discord" "^([Dd]iscord|vesktop)$" 0.8 0.8)
        (
          if machine.laptop then
            scratchpadRule "notes" "^emacs-notes$" 0.55 0.35
          else
            {
              match.app_id = "^emacs-notes$";
              default_scratchpad = "notes";
              default_floating_size_px = {
                width = 680;
                height = 280;
              };
            }
        )
        (
          (scratchpadRule "terminal" "^kitty-dropdown$" 0.85 0.55)
          // lib.optionalAttrs machine.laptop { blur = true; }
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
    scratchpad = [
      {
        name = "scratch";
      }
      {
        name = "terminal";
        spawn_when_empty =
          "kitty --class kitty-dropdown" + lib.optionalString machine.laptop " -o background_opacity=0.90";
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

  home.shellAliases = {
    emacs = "${emacsClient} --create-frame --no-wait";
    et = "${emacsClient} --tty";
  };

  systemd.user.services.emacs-notes = {
    Unit.Description = "Emacs daemon for quick notes capture";
    Service = {
      Type = "notify";
      ExecStart = "/usr/bin/emacs --fg-daemon=notes --eval \"(setq x-resource-name \\\"emacs-notes\\\")\"";
      SuccessExitStatus = 15;
      Restart = "on-failure";
    };
  };

  xdg.configFile."spotify-flags.conf".text = ''
    --ozone-platform=wayland
  '';

  # Spicetify relaunches /opt/spotify/spotify directly, bypassing the wrapper that reads spotify-flags.conf.
  home.activation.spicetifyWaylandFlags = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ini="${config.xdg.configHome}/spicetify/config-xpui.ini"
    if [ -f "$ini" ]; then
      run ${pkgs.gnused}/bin/sed -i 's|^spotify_launch_flags *=.*|spotify_launch_flags   = --ozone-platform=wayland|' "$ini"
    fi
  '';

  programs.umbriel = {
    enable = true;
    # Umbriel comes from the system package manager.
    package = null;
    inherit settings;
  };
}
