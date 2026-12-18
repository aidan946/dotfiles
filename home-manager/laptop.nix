{
  lib,
  config,
  pkgs,
  ...
}:

let
  pill = id: members: {
    inherit id members;
    fill = "surface_container";
    padding = 12.0;
    opacity = 0.92;
    widget_spacing = 8;
  };
  lockWidget = type: width: height: y: settings: {
    inherit type settings;
    output = "eDP-1";
    placement_width = 1804.0;
    placement_height = 1203.0;
    box_width = width;
    box_height = height;
    cx = 902.0;
    cy = y;
  };
  clock =
    width: height: y: format:
    lockWidget "clock" width height y {
      inherit format;
      font_family = "Geist";
      background = false;
      shadow = true;
    };
  # Link originals so the time-based collections never move or duplicate images.
  collections = {
    morning = [
      "wallhaven-211xrg.jpg"
      "wallhaven-21jo2y.png"
      "wallhaven-5y6679.jpg"
      "wallhaven-8gpx71.jpg"
      "wallhaven-e82xxr.jpg"
      "wallhaven-gwvmdd.jpg"
      "wallhaven-jedz2y.png"
      "wallhaven-lyk5eq.jpg"
      "wallhaven-mlz139.png"
      "wallhaven-oglrv9.jpg"
      "wallhaven-po5y9j.jpg"
      "wallhaven-rq6qzq.png"
      "wallhaven-w557rr.jpg"
      "wallhaven-xe7vkl.jpg"
      "wallhaven-yqey3l.jpg"
      "wallhaven-yqvj5g.jpg"
      "wallhaven-zp2vzv.jpg"
    ];
    daydream = [
      "Green_Peace.png"
      "wallhaven-1qdz21.png"
      "wallhaven-21yp59.jpg"
      "wallhaven-d8386j.png"
      "wallhaven-d838pm.png"
      "wallhaven-jeew7y.jpg"
      "wallhaven-jerw1y.jpg"
      "wallhaven-polerm.jpg"
      "wallhaven-qd8v8d.png"
      "wallhaven-rqod21.png"
      "wallhaven-vpywv3.jpg"
      "wallhaven-vpz668.jpg"
      "wallhaven-yqg6r7.jpg"
      "wallhaven-xew98d.jpg"
    ];
    retro = [
      "120523661_p0.jpg"
      "wallhaven-3q3z9d.jpg"
      "wallhaven-3qqqkv.jpg"
      "wallhaven-7jm78v.jpg"
      "wallhaven-7jmqr9.jpg"
      "wallhaven-9oe8yd.jpg"
      "wallhaven-d8oegm.jpg"
      "wallhaven-jel1jq.jpg"
      "wallhaven-jev1dy.png"
      "wallhaven-qrgl87.jpg"
      "wallhaven-qrgvll.png"
      "wallhaven-rqwpjm.jpg"
      "wallpaper.png"
    ];
    dusk = [
      "wallhaven-21jxg6.png"
      "wallhaven-5yzd98.png"
      "wallhaven-7jmmyy.jpg"
      "wallhaven-9ode5x.jpg"
      "wallhaven-9oovg8.jpg"
      "wallhaven-jeej1q.jpg"
      "wallhaven-lyz3d2.png"
      "wallhaven-mlr9v8.jpg"
      "wallhaven-mlrox8.jpg"
      "wallhaven-mlwz78.png"
      "wallhaven-mly2vm.png"
      "wallhaven-ogjjpm.jpg"
      "wallhaven-ogy6zm.jpg"
      "wallhaven-xe6qdv.png"
      "wallhaven-xeeomd.jpg"
      "wallhaven-yqwkgx.png"
    ];
    abstract = [
      "G5uBmitWkAAyk8s.jpg"
      "G5uBmiuXUAAhFRP.jpg"
      "G5uBmivWkAAQ0ue.jpg"
      "G5uBml1W8AA-m9P.jpg"
      "WitchBroom_Meyers_6043.jpg"
      "wallhaven-21jx9m.png"
      "wallhaven-8geypo.png"
      "wallhaven-e8ejjw.jpg"
      "wallhaven-eojxkk.jpg"
      "wallhaven-jerq5m.jpg"
      "wallhaven-k82231.png"
      "wallhaven-lygeoq.png"
      "wallhaven-m9yz68.jpg"
      "wallhaven-og6jkp.png"
      "wallhaven-rqjj3j.png"
      "wallhaven-vpyqm8.jpg"
      "wallhaven-w5126q.jpg"
      "wallhaven-xeko23.png"
      "wallhaven-yqv2wx.jpg"
    ];
    midnight = [
      "137155645_p0.jpg"
      "cornelius-dammrich-2003-mainshot-crop-hd-04.jpg"
      "space.png"
      "wallhaven-21oyv6.jpg"
      "wallhaven-3q5lmy.jpg"
      "wallhaven-5y6915.jpg"
      "wallhaven-5yp7j8.jpg"
      "wallhaven-5yzpe5.jpg"
      "wallhaven-6l7zv6.png"
      "wallhaven-6lpw2w.png"
      "wallhaven-6ly7yw.png"
      "wallhaven-7j1d73.jpg"
      "wallhaven-7jeozo.jpg"
      "wallhaven-8gd69k.jpg"
      "wallhaven-8gr6go.png"
      "wallhaven-ex.png"
      "wallhaven-gw2gyq.png"
      "wallhaven-gwv563.png"
      "wallhaven-gwwdm3.png"
      "wallhaven-k8lxzq.png"
      "wallhaven-k8rkzq.jpg"
      "wallhaven-lyje9y.png"
      "wallhaven-lywevp.jpg"
      "wallhaven-polllj.jpg"
      "wallhaven-poy1zj.png"
      "wallhaven-qrzz57.jpg"
      "wallhaven-vppwv3.jpg"
      "wallhaven-w55o3q.png"
      "wallhaven-xewdj3.jpg"
      "wallhaven-zp523j.jpg"
    ];
  };
  wallpaperDir = "${config.home.homeDirectory}/Pictures/Wallpapers";
  collectionDir = "${config.xdg.dataHome}/umbriel/wallpapers";
  chooseCollection = pkgs.writeShellScript "wallpaper-collection" ''
    set -eu
    case "$(${pkgs.coreutils}/bin/date +%H)" in
      06|07|08|09) name=morning ;;
      10|11|12|13) name=daydream ;;
      14|15|16) name=retro ;;
      17|18|19) name=dusk ;;
      20|21) name=abstract ;;
      *) name=midnight ;;
    esac
    dir="${collectionDir}/$name"
    # An empty collection on another machine should still allow rotation.
    ${pkgs.findutils}/bin/find -L "$dir" -type f -print -quit | grep -q . || dir="${wallpaperDir}"
    current=$(noctalia msg config-get wallpaper.directory) || exit 0
    if [ "$current" != "'$dir'" ]; then
      noctalia msg config-set wallpaper.directory "'$dir'"
    fi
  '';
in
{
  _module.args.machine = {
    laptop = true;
    primary = "eDP-1";
    umbrielOutputs = {
      eDP-1 = {
        workspaces = 9;
        workspace_axis = "horizontal";
        scale = 1.25;
      };
    };
    mangoMonitors = [ "name:eDP-1,scale:1.25" ];
  };

  xdg.configFile."niri/outputs.kdl".text = ''
    output "eDP-1" {
        mode "2256x1504@60.001"
        scale 1.25
    }
  '';

  xdg.dataFile = lib.concatMapAttrs (
    name: files:
    lib.genAttrs (map (file: "umbriel/wallpapers/${name}/${file}") files) (path: {
      source = config.lib.file.mkOutOfStoreSymlink "${wallpaperDir}/${baseNameOf path}";
    })
  ) collections;

  # Noctalia handles shuffling, pause and fullscreen. Only change the source here.
  systemd.user.services.wallpaper-collection = {
    Unit.Description = "Select the Noctalia wallpaper collection for local time";
    Service = {
      Type = "oneshot";
      ExecStart = chooseCollection;
    };
  };
  systemd.user.timers.wallpaper-collection = {
    Unit.Description = "Update wallpaper collection at time boundaries";
    Timer = {
      OnCalendar = "*-*-* 00,06,10,14,17,20,22:00:00";
      OnStartupSec = "30s";
      OnUnitActiveSec = "30min"; # Catch a late shell start or resume.
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
  # Native Wayland clients may search only the standard user icon paths.
  home.file.".icons/Bibata-Modern-Ice".source =
    "${pkgs.bibata-cursors}/share/icons/Bibata-Modern-Ice";
  home.file.".local/share/icons/Bibata-Modern-Ice".source =
    "${pkgs.bibata-cursors}/share/icons/Bibata-Modern-Ice";
  home.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "28";
  };
  dconf.settings."org/gnome/desktop/interface" = {
    font-name = "Geist 11";
    cursor-theme = "Bibata-Modern-Ice";
    cursor-size = 28;
  };
  programs.kitty.settings = {
    tab_bar_min_tabs = lib.mkForce 2;
    window_padding_width = lib.mkForce 12;
    cursor_trail = 2;
    cursor_trail_start_threshold = 4;
  };
  home.shellAliases.umbfetch = "fastfetch --config ${config.xdg.configHome}/fastfetch/umbriel.json";
  xdg.configFile."fastfetch/umbriel.json".text = builtins.toJSON {
    logo = {
      type = "data";
      source = ''
        $2✦       $1.---.
              .'     '.   $2·
        $2⋆   $1/    $2✧    $1/
          $2.-/--------/--.
         ( $1/        /  $2.'
          '-$1._____.-$2'    ✦
      '';
      color = {
        "1" = "38;2;180;190;254";
        "2" = "38;2;245;194;231";
      };
    };
    display = {
      separator = "   ";
      color.keys = "38;2;180;190;254";
    };
    modules = [
      "title"
      "break"
      "os"
      "wm"
      "shell"
      "uptime"
    ];
  };
  fonts.fontconfig.defaultFonts.sansSerif = [ "Geist" ];

  # KDE and GTK also write these files. Preserve their other settings.
  home.activation.laptopFonts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x /usr/bin/kwriteconfig6 ]; then
      for key in font menuFont toolBarFont; do
        run /usr/bin/kwriteconfig6 --file kdeglobals --group General --key "$key" "Geist,11,-1,5,50,0,0,0,0,0"
      done
      run /usr/bin/kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Bibata-Modern-Ice
      run /usr/bin/kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 28
      for version in 3 4; do
        run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-cursor-theme-name Bibata-Modern-Ice
        run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-cursor-theme-size 28
        run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-font-name "Geist 11"
      done
    fi
  '';

  programs.noctalia.settings = {
    bar.default = {
      start = lib.mkForce [ "group:activity" ];
      center = lib.mkForce [ "group:time" ];
      end = lib.mkForce [ "group:status" ];
      capsule_group = [
        (pill "activity" [
          "workspaces"
          "cat"
          "media"
        ])
        (pill "time" [
          "date"
          "clock"
        ])
        (pill "status" [
          "tray"
          "notifications"
          "network"
          "battery"
          "control-center"
        ])
      ];
      capsule_thickness = 1.0;
      padding = 0;
      dead_zone.click_through = true;
      scale = lib.mkForce 1.0;
      thickness = lib.mkForce 32;
      background_opacity = lib.mkForce 0.0;
      radius = lib.mkForce 10;
    };
    wallpaper = {
      automation = {
        enabled = true;
        interval_seconds = 1800;
        order = "random";
        pause_on_fullscreen = true;
      };
      transition = [ "fade" ];
      transition_duration = 750.0;
    };
    widget = {
      cat.type = "noctalia/bongocat:cat";
      media.peek = true;
      workspaces = {
        style = "regular";
        show_labels = false;
        pill_scale = 0.6;
        active_pill_size = 2.5;
        inactive_pill_size = 1.0;
      };
      battery = {
        display_mode = "graphic";
        font_scale = 0.75;
      };
    };
    lockscreen = {
      tint_intensity = 0.42;
      transition = [ "fade" ];
      transition_duration = 350.0;
    };
    lockscreen_widgets = {
      enabled = lib.mkForce true;
      widget_order = [
        "time"
        "date"
        "lockscreen-login-box@eDP-1"
      ];
      grid.visible = false;
      widget = {
        time = clock 520.0 152.0 306.0 "{:%-I:%M}";
        date = clock 390.0 42.0 408.0 "{:%A, %-d %B}";
        "lockscreen-login-box@eDP-1" = lockWidget "login_box" 720.0 230.0 820.0 {
          background_color = "surface_container";
          background_opacity = 0.86;
          background_radius = 18.0;
          center_password_text = true;
          input_radius = 10.0;
          layout = "regular";
          show_media = true;
          show_media_controls = true;
          show_weather = true;
          show_session_buttons = true;
        };
      };
    };
  };
}
