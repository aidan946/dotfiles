{ lib, config, ... }:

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

  dconf.settings."org/gnome/desktop/interface".font-name = "Geist 11";
  fonts.fontconfig.defaultFonts.sansSerif = [ "Geist" ];

  # KDE and GTK also write these files. Preserve their other settings.
  home.activation.laptopFonts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x /usr/bin/kwriteconfig6 ]; then
      for key in font menuFont toolBarFont; do
        run /usr/bin/kwriteconfig6 --file kdeglobals --group General --key "$key" "Geist,11,-1,5,50,0,0,0,0,0"
      done
      for version in 3 4; do
        run /usr/bin/kwriteconfig6 --file "${config.xdg.configHome}/gtk-$version.0/settings.ini" --group Settings --key gtk-font-name "Geist 11"
      done
    fi
  '';

  programs.noctalia.settings = {
    bar.default = {
      end = lib.mkForce [
        "tray"
        "notifications"
        "network"
        "battery"
        "control-center"
      ];
      scale = lib.mkForce 1.0;
      thickness = lib.mkForce 32;
      background_opacity = lib.mkForce 0.85;
      radius = lib.mkForce 10;
    };
    wallpaper = {
      automation = {
        enabled = true;
        interval_seconds = 1800;
        order = "random";
      };
      transition = [ "fade" ];
      transition_duration = 750.0;
    };
    widget = {
      battery = {
        display_mode = "graphic";
        font_scale = 0.75;
      };
    };
    lockscreen_widgets = {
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
  };
}
