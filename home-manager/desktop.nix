{
  _module.args.machine = {
    laptop = false;
    primary = "DP-3";
    umbrielOutputs = {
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
        mode = "3440x1440@144.001";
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
    };
    umbrielStyle = {
      border_width = 2;
      corner_radius = 8;
      blur_radius = 6;
      shadow_softness = 16;
      shadow_offset_y = 4;
      gap = 8;
      strut = 4;
    };
    mangoMonitors = [
      "name:DP-2,width:1920,height:1080,refresh:239.761,x:3440,y:360"
      "name:DP-3,width:3440,height:1440,refresh:144.001,x:0,y:0"
    ];
  };

  xdg.configFile."niri/outputs.kdl".source = ../niri/outputs-desktop.kdl;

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
