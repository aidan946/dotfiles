{
  imports = [
    ../nix/noctalia-redesign.nix
    ../nix/wallpaper-collections.nix
  ];

  my.uiFontSize = 11;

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
    umbrielStyle = {
      border_width = 2;
      corner_radius = 10;
      blur_radius = 8;
      shadow_softness = 22;
      shadow_offset_y = 6;
      gap = 6;
      strut = 2;
    };
    mangoMonitors = [ "name:eDP-1,scale:1.25" ];
  };

  xdg.configFile."niri/outputs.kdl".text = ''
    output "eDP-1" {
        mode "2256x1504@60.001"
        scale 1.25
    }
  '';
}
