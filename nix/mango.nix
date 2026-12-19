{
  config,
  lib,
  machine,
  wallpapers,
  pkgs,
  ...
}:

let
  vault = config.home.sessionVariables.OBSIDIAN_VAULT;

  radius = 12;
  innerGap = 8;
  outerGap = 12;
  border = 2;

  mmsg = pkgs.writeShellScript "mango-ipc" ''
    exec "$(command -v mmsg || printf '%s\n' ${pkgs.mango}/bin/mmsg)" "$@"
  '';

  startSession = pkgs.writeShellScript "start-mango-session" ''
    set -eu
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd --all
    systemctl --user start --no-block mango-session.target emacs.service emacs-notes.service
    trap 'systemctl --user stop --no-block mango-session.target' EXIT
    trap 'exit 0' HUP INT TERM
    # The compositor closes its IPC stream when the session ends.
    ${mmsg} watch all-monitors >/dev/null
  '';

  duxShell = import ./dux-shell.nix {
    inherit
      config
      lib
      machine
      wallpapers
      pkgs
      mmsg
      radius
      innerGap
      outerGap
      border
      ;
  };
  inherit (duxShell) dms wallpaper;

  openCapture = pkgs.writeShellScript "open-capture" ''
    systemctl --user start emacs-notes.service
    exec emacsclient -s notes -e "(my/capture)"
  '';
  # Named scratchpads: SUPER+<key> toggles the window with <app_id>, spawning <cmd> if absent.
  scratchpads = [
    {
      key = "BackSpace";
      appId = "kitty-dropdown";
      cmd =
        "kitty --class kitty-dropdown" + lib.optionalString machine.laptop " -o background_opacity=0.90";
    }
    {
      key = "n";
      appId = "emacs-notes";
      cmd = "${openCapture}";
    }
    {
      key = "d";
      appId = "vesktop";
      cmd = "vesktop";
    }
    {
      key = "m";
      appId = "spotify";
      cmd = "spotify";
    }
  ];

  cfg = {
    settings = {
      sync_obj_enable = 1;

      blur = 1;
      blur_layer = 1;
      blur_optimized = 1;
      blur_params_num_passes = 2;
      blur_params_radius = 5;
      blur_params_noise = "0.02";
      blur_params_brightness = "0.9";
      blur_params_contrast = "0.9";
      blur_params_saturation = "1.2";
      shadows = 1;
      layer_shadows = 0;
      shadow_only_floating = 1;
      shadows_size = 8;
      shadows_blur = 18;
      shadows_position_x = 0;
      shadows_position_y = 4;
      shadows_color = "0x00000040";
      border_radius = radius;
      no_radius_when_single = 0;
      focused_opacity = "1.0";
      unfocused_opacity = "1.0";
      dim_enable = 0;
      dim_focused_color = "0x00000000";
      dim_unfocused_color = "0x00000055";

      animations = 1;
      layer_animations = 1;
      animation_type_open = "zoom";
      animation_type_close = "zoom";
      animation_fade_in = 1;
      animation_fade_out = 1;
      tag_animation_direction = 1;
      zoom_initial_ratio = "0.98";
      zoom_end_ratio = "0.99";
      fade_in_begin_opacity = "0.75";
      fade_out_begin_opacity = "0.8";
      animation_duration_move = 150;
      animation_duration_open = 145;
      animation_duration_tag = 180;
      animation_duration_close = 110;
      animation_duration_focus = 0;
      animation_curve_open = "0.46,1.0,0.29,1";
      animation_curve_move = "0.46,1.0,0.29,1";
      animation_curve_tag = "0.46,1.0,0.29,1";
      animation_curve_close = "0.08,0.92,0,1";
      animation_curve_focus = "0.46,1.0,0.29,1";
      animation_curve_opacity_fade_out = "0.5,0.5,0.5,0.5";
      animation_curve_opacity_fade_in = "0.46,1.0,0.29,1";

      scroller_structs = 20;
      scroller_default_proportion = "0.5";
      scroller_focus_center = 0;
      scroller_prefer_center = 0;
      edge_scroller_pointer_focus = 1;
      edge_scroller_focus_allow_speed = "0.0";
      scroller_default_proportion_single = "1.0";
      scroller_proportion_preset = "0.333,0.4,0.5,0.6,0.667,1.0";

      # Master-Stack Layout Setting
      new_is_master = 1;
      default_master_factor = "0.62";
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
      overview_gap_inner = innerGap;
      overview_gap_outer = 2 * outerGap;
      overcircle_center_ratio = "0.5";
      title_message_bar_height = 52;
      title_message_bar_gap = 20;
      workspace_overview_border_width = 2;
      workspace_overview_gap = innerGap;
      workspace_overview_drag_threshold = 5;
      workspace_overview_occupied_keep_seen_tags = 1;
      workspace_overview_scroll_direction = "vertical";
      workspace_overview_scroll_ratio = "0.8";
      workspace_overview_drag_scroll_speed = "1.5";
      workspace_overview_scroll_decel_start_interval = 50;
      workspace_overview_scroll_decel_gain = "0.5";
      workspace_overview_focused_dim_opacity = "0.0";
      workspace_overview_unfocused_dim_opacity = "0.2";
      animation_duration_workspace_overview_open = 190;
      animation_duration_workspace_overview_close = 150;
      animation_duration_workspace_overview_move = 160;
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
      cursor_size = config.home.pointerCursor.size;
      drag_tile_to_tile = 1;

      # keyboard
      repeat_rate = 40;
      repeat_delay = 200;
      numlock_on = 1;
      xkb_rules_layout = "au";
      xkb_rules_options = "caps:escape";
      # mouse
      # need relogin to make it apply
      mouse_natural_scrolling = 0;
      # 1 = flat (no acceleration)
      mouse_accel_profile = 1;
      # Appearance
      gap_inner_horizontal = innerGap;
      gap_inner_vertical = innerGap;
      gap_outer_horizontal = outerGap;
      gap_outer_vertical = outerGap;
      scratchpad_width_ratio = "0.84";
      scratchpad_height_ratio = "0.8";
      border_px = border;
    }
    // lib.optionalAttrs machine.laptop {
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
    };
    env = [
      "QT_QPA_PLATFORMTHEME,gtk3"
      "QT_STYLE_OVERRIDE,Fusion"
    ];
    exec_once = [ "${startSession}" ];
    monitor_rule = machine.mangoMonitors;
    tag_rule = [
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
      "SUPER,a,spawn,${dms} ipc call dash toggle overview"
      "SUPER,c,spawn,${dms} ipc call clipboard toggle"
      "SUPER+ALT,w,spawn,${dms} ipc call dash toggle wallpaper"
      "SUPER+CTRL,w,spawn,${wallpaper} toggle"
      "SUPER,bracketright,spawn,${wallpaper} next"
      "SUPER,bracketleft,spawn,${wallpaper} prev"
      "SUPER,t,spawn,kitty"
      "NONE,Print,spawn,${dms} screenshot"
      "SHIFT,Print,spawn,${dms} screenshot full"
      "CTRL,Print,spawn,${dms} screenshot window"
      "SUPER+SHIFT,Escape,spawn,${dms} ipc call powermenu toggle"
      "SUPER,b,spawn,zen-browser"
      "SUPER,e,spawn,dfiles"
      "SUPER,space,spawn,${dms} ipc call spotlight toggle"
      "SUPER,x,spawn,emacsclient --alternate-editor= --create-frame --no-wait"
      "SUPER,q,killclient,"
      "SUPER,Escape,spawn,${dms} ipc call lock lock"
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
    ]
    ++ lib.optional (!machine.laptop) "SUPER+SHIFT,p,spawn_shell,~/.config/mango/toggle-monitors.sh"
    ++ [
      # ---------------------------------------------------------------- window state
      "SUPER,v,togglefloating,"
      "SUPER,p,toggleglobal,"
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
      "SUPER+CTRL+ALT,n,switch_layout"
      # resize (umbriel Mod+Minus/Equal)
      "SUPER,minus,resizewin,-40,+0"
      "SUPER,equal,resizewin,+40,+0"
      "SUPER+CTRL,minus,resizewin,+0,-40"
      "SUPER+CTRL,equal,resizewin,+0,+40"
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
      "SUPER+CTRL,1,toggleview,1"
      "SUPER+CTRL,2,toggleview,2"
      "SUPER+CTRL,3,toggleview,3"
      "SUPER+CTRL,4,toggleview,4"
      "SUPER+CTRL,5,toggleview,5"
      "SUPER+CTRL,6,toggleview,6"
      "SUPER+CTRL,7,toggleview,7"
      "SUPER+CTRL,8,toggleview,8"
      "SUPER+CTRL,9,toggleview,9"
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
      "SUPER,i,minimized,"
      "SUPER+SHIFT,i,restore_minimized"
    ]
    ++ map (s: "SUPER,${s.key},toggle_named_scratchpad,${s.appId},none,${s.cmd}") scratchpads
    ++ [
      # ---------------------------------------------------------------- notes
      "SUPER+SHIFT,n,spawn,emacsclient --alternate-editor= -cn ${vault}/Inbox.md"
      "SUPER+ALT,n,spawn,xdg-open obsidian://daily?vault=${baseNameOf vault}"
      "SUPER+CTRL,n,spawn,obsidian"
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
      # ---------------------------------------------------------------- media keys (via Dux OSD, work while locked)
      "NONE,XF86AudioRaiseVolume,spawn,${dms} ipc call audio increment 4"
      "NONE,XF86AudioLowerVolume,spawn,${dms} ipc call audio decrement 4"
      "NONE,XF86AudioMute,spawn,${dms} ipc call audio mute"
      "NONE,XF86AudioPlay,spawn,${dms} ipc call mpris playPause"
      "NONE,XF86AudioNext,spawn,${dms} ipc call mpris next"
      "NONE,XF86AudioPrev,spawn,${dms} ipc call mpris previous"
      "NONE,XF86MonBrightnessUp,spawn,${dms} ipc call brightness increment 5 \"\""
      "NONE,XF86MonBrightnessDown,spawn,${dms} ipc call brightness decrement 5 \"\""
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
    gesturebind = lib.optionals machine.laptop [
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
    layer_rule = [ "no_animation:1,no_blur:1,layer_name:^(quickshell|dms:.*)$" ];
    window_rule = [
      # Window rule
      "is_floating:1,app_id:^[Ss]potify$,width:1080,height:760"
    ]
    ++ map (s: "is_named_scratchpad:1,app_id:^${s.appId}$") scratchpads
    ++ [
      "is_floating:1,title:^(Picture-in-Picture|Picture in picture)$"
    ];
  };

  kv = k: v: "${k}=${toString v}";
  section = attrs: lib.concatStringsSep "\n" (lib.mapAttrsToList kv attrs);
  repeated = k: lib.concatMapStringsSep "\n" (kv k) (cfg.${k} or [ ]);
in
{
  imports = [ duxShell.homeModule ];

  # Started by mango's exec_once after it imports WAYLAND_DISPLAY into systemd.
  systemd.user.targets.mango-session.Unit = {
    Description = "Mango session";
    BindsTo = [ "graphical-session.target" ];
    After = [ "graphical-session.target" ];
  };

  xdg.configFile."mango/config.conf".text =
    lib.concatStringsSep "\n\n" (
      [
        (section cfg.settings)
        "source-optional=~/.config/mango/dms/colors.conf"
        "source-optional=~/.config/mango/dms/windowrules.conf"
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

}
