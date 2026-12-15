{ lib, ... }:

let
  c = import ./colors.nix;
  hex = name: alpha: "0x${c.${name}}${alpha}";

  cfg = {
    settings = {
      sync_obj_enable = 1;
      # Window effect
      blur = 0;
      blur_layer = 0;
      blur_optimized = 1;
      blur_params_num_passes = 2;
      blur_params_radius = 5;
      blur_params_noise = "0.02";
      blur_params_brightness = "0.9";
      blur_params_contrast = "0.9";
      blur_params_saturation = "1.2";
      shadows = 0;
      layer_shadows = 0;
      shadow_only_floating = 1;
      shadows_size = 10;
      shadows_blur = 15;
      shadows_position_x = 0;
      shadows_position_y = 0;
      shadows_color = "0x000000ff";
      border_radius = 6;
      no_radius_when_single = 0;
      focused_opacity = "1.0";
      unfocused_opacity = "1.0";
      dim_enable = 0;
      dim_focused_color = "0x00000000";
      dim_unfocused_color = "0x00000055";
      # Animation Configuration(support type:zoom,slide)
      # tag_animation_direction: 1-horizontal,0-vertical
      animations = 1;
      layer_animations = 1;
      animation_type_open = "slide";
      animation_type_close = "slide";
      animation_fade_in = 1;
      animation_fade_out = 1;
      tag_animation_direction = 1;
      zoom_initial_ratio = "0.4";
      zoom_end_ratio = "0.8";
      fade_in_begin_opacity = "0.5";
      fade_out_begin_opacity = "0.8";
      animation_duration_move = 500;
      animation_duration_open = 400;
      animation_duration_tag = 350;
      animation_duration_close = 800;
      animation_duration_focus = 0;
      animation_curve_open = "0.46,1.0,0.29,1";
      animation_curve_move = "0.46,1.0,0.29,1";
      animation_curve_tag = "0.46,1.0,0.29,1";
      animation_curve_close = "0.08,0.92,0,1";
      animation_curve_focus = "0.46,1.0,0.29,1";
      animation_curve_opacity_fade_out = "0.5,0.5,0.5,0.5";
      animation_curve_opacity_fade_in = "0.46,1.0,0.29,1";
      # Scroller Layout Setting
      scroller_structs = 20;
      scroller_default_proportion = "0.5";
      scroller_focus_center = 0;
      scroller_prefer_center = 0;
      edge_scroller_pointer_focus = 1;
      edge_scroller_focus_allow_speed = "0.0";
      scroller_default_proportion_single = "1.0";
      scroller_proportion_preset = "0.333,0.5,0.667";
      # Master-Stack Layout Setting
      new_is_master = 1;
      default_master_factor = "0.55";
      default_master_count = 1;
      tag_num = 9;
      smart_gaps = 0;
      # Dwindle Layout Setting
      dwindle_smart_split = 0;
      dwindle_drop_simple_split = 1;
      dwindle_manual_split = 0;
      dwindle_horizontal_split = 1;
      dwindle_vertical_split = 1;
      dwindle_preserve_split = 0;
      # Monocle Layout Setting
      monocle_tab_mode = 1;
      monocle_no_border = 0;
      monocle_no_gap = 0;
      monocle_no_radius = 0;
      # Deck Layout Setting
      deck_tab_mode = 1;
      # Overview Setting
      hotarea_size = 10;
      enable_hotarea = 0;
      hotarea_disable_on_fullscreen = 1;
      overview_gap_inner = 5;
      overview_gap_outer = 30;
      overcircle_center_ratio = "0.5";
      title_message_bar_height = 52;
      title_message_bar_gap = 20;
      workspace_overview_border_width = 2;
      workspace_overview_gap = 5;
      workspace_overview_drag_threshold = 5;
      workspace_overview_occupied_keep_seen_tags = 1;
      workspace_overview_scroll_direction = "vertical";
      workspace_overview_scroll_ratio = "0.8";
      workspace_overview_drag_scroll_speed = "1.5";
      workspace_overview_scroll_decel_start_interval = 50;
      workspace_overview_scroll_decel_gain = "0.5";
      workspace_overview_focused_dim_opacity = "0.0";
      workspace_overview_unfocused_dim_opacity = "0.2";
      animation_duration_workspace_overview_open = 260;
      animation_duration_workspace_overview_close = 260;
      animation_duration_workspace_overview_move = 382;
      animation_curve_workspace_overview_open = "0.333333,1.0,0.666667,1.0";
      animation_curve_workspace_overview_close = "0.333333,1.0,0.666667,1.0";
      animation_curve_workspace_overview_move = "0.26,0.99,0.26,1.0";
      # Misc
      no_border_when_single = 0;
      focus_on_activate = 1;
      axis_bind_apply_timeout = 100;
      idle_inhibit_ignore_visible = 0;
      idle_inhibit_when_fullscreen = 0;
      sloppy_focus = 1;
      warp_cursor = 1;
      focus_cross_monitor = 0;
      focus_direction_only_zone_overlap = 1;
      focus_cross_tag = 0;
      enable_floating_snap = 0;
      snap_distance = 30;
      float_full_to_top = 0;
      cursor_size = 24;
      drag_tile_to_tile = 1;
      drag_tile_small = 1;
      # keyboard
      repeat_rate = 40;
      repeat_delay = 200;
      numlock_on = 1;
      xkb_rules_layout = "au";
      xkb_rules_options = "caps:escape";
      # Trackpad
      # need relogin to make it apply
      disable_trackpad = 0;
      tap_to_click = 1;
      tap_and_drag = 1;
      drag_lock = 1;
      trackpad_natural_scrolling = 1;
      trackpad_scroll_factor = "0.5";
      trackpad_disable_while_typing = 1;
      trackpad_left_handed = 0;
      trackpad_middle_button_emulation = 0;
      swipe_min_threshold = 1;
      # mouse
      # need relogin to make it apply
      mouse_natural_scrolling = 0;
      # 1 = flat (no acceleration)
      mouse_accel_profile = 1;
      # Appearance
      gap_inner_horizontal = 5;
      gap_inner_vertical = 5;
      gap_outer_horizontal = 10;
      gap_outer_vertical = 10;
      scratchpad_width_ratio = "0.8";
      scratchpad_height_ratio = "0.9";
      border_px = 4;
    };
    exec_once = [
      # Autostart (same as umbriel [general].autostart)
      "dbus-update-activation-environment --systemd --all"
      "vicinae server"
      "noctalia"
      "wl-paste --type text --watch cliphist store"
    ];
    env = [
      # Environment
      "QT_QPA_PLATFORMTHEME,kde"
    ];
    monitor_rule = [
      "name:DP-2,width:1920,height:1080,refresh:239.761,x:3440,y:360"
      "name:DP-3,width:3440,height:1440,refresh:144.001,x:0,y:0"
      "name:eDP-1,scale:1.25"
    ];
    tag_rule = [
      # layout support:
      # tile,scroller,grid,deck,monocle,center_tile,vertical_tile,vertical_scroller
      "id:1,layout_name:dwindle"
      "id:2,layout_name:dwindle"
      "id:3,layout_name:dwindle"
      "id:4,layout_name:dwindle"
      "id:5,layout_name:dwindle"
      "id:6,layout_name:dwindle"
      "id:7,layout_name:dwindle"
      "id:8,layout_name:dwindle"
      "id:9,layout_name:dwindle"
    ];
    bind = [
      # ---------------------------------------------------------------- apps / session
      "SUPER,t,spawn,ghostty"
      "SUPER,b,spawn,zen-browser"
      "SUPER,e,spawn,luciole"
      "SUPER,space,spawn,vicinae toggle"
      "SUPER,q,killclient,"
      "SUPER,Escape,quit"
      "SUPER+CTRL,r,reload_config"
      # ---------------------------------------------------------------- focus (vim keys + arrows)
      "SUPER,h,focusdir,left"
      "SUPER,j,focusdir,down"
      "SUPER,k,focusdir,up"
      "SUPER,l,focusdir,right"
      "SUPER,Up,focusdir,up"
      "SUPER,Down,focusdir,down"
      "SUPER,F1,focusstack,next"
      # ---------------------------------------------------------------- move window
      "SUPER+SHIFT,h,move_client,left"
      "SUPER+SHIFT,j,move_client,down"
      "SUPER+SHIFT,k,move_client,up"
      "SUPER+SHIFT,l,move_client,right"
      "SUPER+SHIFT,Left,move_client,left"
      "SUPER+SHIFT,Down,move_client,down"
      "SUPER+SHIFT,Up,move_client,up"
      "SUPER+SHIFT,Right,move_client,right"
      # ---------------------------------------------------------------- monitors
      "SUPER+CTRL,h,focusmon,left"
      "SUPER+CTRL,j,focusmon,down"
      "SUPER+CTRL,k,focusmon,up"
      "SUPER+CTRL,l,focusmon,right"
      "SUPER+CTRL+SHIFT,h,tagmon,left"
      "SUPER+CTRL+SHIFT,j,tagmon,down"
      "SUPER+CTRL+SHIFT,k,tagmon,up"
      "SUPER+CTRL+SHIFT,l,tagmon,right"
      # turn external monitors off/on (umbriel: dpms-off)
      "SUPER+SHIFT,p,spawn_shell,~/.config/mango/toggle-monitors.sh"
      # ---------------------------------------------------------------- window state
      "SUPER,v,togglefloating,"
      "SUPER,p,toggleglobal,"
      "SUPER,g,toggleglobal,"
      "SUPER,f,togglemaximizescreen,"
      "SUPER+CTRL,f,togglefakefullscreen,"
      "SUPER+SHIFT,f,togglefullscreen,"
      "SUPER+ALT,o,toggleoverlay,"
      # ---------------------------------------------------------------- layout
      "SUPER,r,switch_proportion_preset,"
      "SUPER+SHIFT,r,set_proportion,1.0"
      "SUPER,comma,scroller_stack,left"
      "SUPER,period,scroller_stack,right"
      "alt+super+ctrl,Left,scroller_stack,left"
      "alt+super+ctrl,Right,scroller_stack,right"
      "alt+super+ctrl,Up,scroller_stack,up"
      "alt+super+ctrl,Down,scroller_stack,down"
      "SUPER+ALT,t,dwindle_toggle_split_direction"
      # tabbed view: monocle (tab_mode on); SUPER+SHIFT+W back to dwindle
      "SUPER,w,setlayout,monocle"
      "SUPER+SHIFT,w,setlayout,dwindle"
      "SUPER+ALT,Right,focusstack,next"
      "SUPER+ALT,Left,focusstack,prev"
      "SUPER,n,switch_layout"
      # ---------------------------------------------------------------- overview
      "SUPER,o,toggleworkspaceoverview,all"
      "SUPER+SHIFT,o,toggleoverview,"
      "ALT,Tab,overcircle,next"
      # ---------------------------------------------------------------- tags (workspaces)
      "SUPER,1,view,1,0"
      "SUPER,2,view,2,0"
      "SUPER,3,view,3,0"
      "SUPER,4,view,4,0"
      "SUPER,5,view,5,0"
      "SUPER,6,view,6,0"
      "SUPER,7,view,7,0"
      "SUPER,8,view,8,0"
      "SUPER,9,view,9,0"
      # tag: move client to the tag and focus it
      # tagsilent: move client to the tag and not focus it
      "SUPER+SHIFT,1,tag,1,0"
      "SUPER+SHIFT,2,tag,2,0"
      "SUPER+SHIFT,3,tag,3,0"
      "SUPER+SHIFT,4,tag,4,0"
      "SUPER+SHIFT,5,tag,5,0"
      "SUPER+SHIFT,6,tag,6,0"
      "SUPER+SHIFT,7,tag,7,0"
      "SUPER+SHIFT,8,tag,8,0"
      "SUPER+SHIFT,9,tag,9,0"
      "SUPER,Left,viewtoleft,0"
      "SUPER,Right,viewtoright,0"
      "SUPER,Prior,viewtoleft_have_client,0"
      "SUPER,Next,viewtoright_have_client,0"
      "SUPER+CTRL,Left,tagtoleft,0"
      "SUPER+CTRL,Right,tagtoright,0"
      # ---------------------------------------------------------------- scratchpad (mango scratchpad = minimized windows)
      "SUPER+SHIFT,Return,minimized,"
      "SUPER,Return,toggle_scratchpad"
      "SUPER+CTRL,Return,restore_minimized"
      "SUPER,Tab,toggle_scratchpad"
      "SUPER,i,minimized,"
      "SUPER+SHIFT,i,restore_minimized"
      # ---------------------------------------------------------------- gaps
      "SUPER+ALT,x,incgaps,1"
      "SUPER+ALT,z,incgaps,-1"
      "SUPER+ALT,r,togglegaps"
      # ---------------------------------------------------------------- floating move / resize (keyboard)
      "SUPER+ALT+SHIFT,Up,movewin,+0,-50"
      "SUPER+ALT+SHIFT,Down,movewin,+0,+50"
      "SUPER+ALT+SHIFT,Left,movewin,-50,+0"
      "SUPER+ALT+SHIFT,Right,movewin,+50,+0"
      "SUPER+CTRL+SHIFT,Up,resizewin,+0,-50"
      "SUPER+CTRL+SHIFT,Down,resizewin,+0,+50"
      "SUPER+CTRL+SHIFT,Left,resizewin,-50,+0"
      "SUPER+CTRL+SHIFT,Right,resizewin,+50,+0"
    ];
    bindl = [
      # ---------------------------------------------------------------- media keys (via noctalia OSD, work while locked)
      "NONE,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
      "NONE,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
      "NONE,XF86AudioMute,spawn,noctalia msg volume-mute"
      "NONE,XF86AudioPlay,spawn,noctalia msg media toggle"
      "NONE,XF86AudioNext,spawn,noctalia msg media next"
      "NONE,XF86AudioPrev,spawn,noctalia msg media previous"
      "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
      "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"
    ];
    mousebind = [
      # Mouse Button Bindings
      # btn_left and btn_right can't bind none mod key
      "SUPER,btn_left,moveresize,curmove"
      "NONE,btn_middle,togglemaximizescreen,0"
      "SUPER,btn_right,moveresize,curresize"
    ];
    axisbind = [
      # Axis Bindings (umbriel: Mod+Wheel focuses left/right)
      "SUPER,UP,focusdir,left"
      "SUPER,DOWN,focusdir,right"
    ];
    gesturebind = [
      # Gesture Bindings
      "none,left,3,focusdir,left"
      "none,right,3,focusdir,right"
      "none,up,3,focusdir,up"
      "none,down,3,focusdir,down"
      "none,right,4,viewprev_have_client"
      "none,left,4,viewnext_have_client"
      "none,up,4,enteroverview"
      "none,down,4,leaveoverview"
    ];
    window_rule = [
      # Window rule
      "is_floating:1,width:1020,height:900,app_id:^dev.noctalia.Noctalia$"
      "is_floating:1,title:^(Picture-in-Picture|Picture in picture)$"
      "no_fade_in:1,no_fade_out:1,app_id:^vicinae"
    ];
    layer_rule = [
      # layer rule
      "no_animation:1,layer_name:vicinae"
    ];
  };

  colors = {
    root_color = hex "surface" "ff";
    border_color = hex "outline" "ff";
    drop_color = hex "primary" "80";
    split_color = hex "tertiary" "ff";
    focus_color = hex "primary" "ff";
    maximized_screen_color = hex "secondary" "ff";
    urgent_color = hex "error" "ff";
    scratchpad_color = hex "tertiary" "ff";
    global_color = hex "primary_container" "ff";
    overlay_color = hex "secondary_container" "ff";
  }
  //
    lib.concatMapAttrs
      (prefix: _: {
        "${prefix}_decorate_fg_color" = hex "on_surface" "ff";
        "${prefix}_decorate_bg_color" = hex "surface_container_high" "ff";
        "${prefix}_decorate_focus_fg_color" = hex "on_primary" "ff";
        "${prefix}_decorate_focus_bg_color" = hex "primary" "ff";
        "${prefix}_decorate_border_color" = hex "outline" "ff";
      })
      {
        jump_label = null;
        group_bar = null;
        tab_bar = null;
        title_message_bar = null;
      };

  kv = k: v: "${k}=${toString v}";
  section = attrs: lib.concatStringsSep "\n" (lib.mapAttrsToList kv attrs);
  repeated = k: lib.concatMapStringsSep "\n" (kv k) (cfg.${k} or [ ]);
in
{
  xdg.configFile."mango/config.conf".text =
    lib.concatStringsSep "\n\n" (
      [
        (section cfg.settings)
        (section colors)
        "source-optional=~/.config/mango/noctalia.conf"
      ]
      ++ map repeated [
        "env"
        "exec_once"
        "monitor_rule"
        "tag_rule"
        "window_rule"
        "layer_rule"
        "bind"
        "bindl"
        "mousebind"
        "axisbind"
        "gesturebind"
      ]
    )
    + "\n";

  xdg.configFile."mango/toggle-monitors.sh" = {
    executable = true;
    text = ''
      #!/bin/sh
      # Toggle both desktop monitors (DP-3 + DP-2) using mango's built-in toggle_monitor.
      mmsg dispatch toggle_monitor,DP-3
      mmsg dispatch toggle_monitor,DP-2
    '';
  };
}
