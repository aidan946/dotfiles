# Capsule bar and lock screen redesign, layered over noctalia.nix.
# The lock screen placement is measured for the laptop's 2256x1504 panel at 1.25x.
{ lib, ... }:

let
  capsuleOpacity = 0.92;
  pill = id: members: {
    inherit id members;
    fill = "surface";
    padding = 12.0;
    opacity = capsuleOpacity;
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
      font_family = "Inter";
      background = false;
      shadow = true;
    };
in
{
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
    # Attached panels inherit the transparent bar behind the capsules.
    shell.panel = {
      control_center_placement = "floating";
      open_near_click_control_center = true;
    };
    widget = {
      cat.type = "noctalia/bongocat:cat";
      media.peek = true;
      tray = {
        detached_panel = true;
        drawer_background_opacity = capsuleOpacity;
      };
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
