{ pkgs, ... }:

{
  programs.herdr = {
    enable = true;
    mutableSettings = true;
    settings = {
      onboarding = false;

      keys = {
        prefix = "ctrl+s";
        next_tab = [
          "prefix+n"
          "ctrl+alt+]"
        ];
        previous_tab = [
          "prefix+p"
          "ctrl+alt+["
        ];
        switch_workspace = [ "prefix+shift+1..9" ];
        navigate_workspace_up = [ "k" ];
        navigate_workspace_down = [ "j" ];
      };

      ui = {
        sidebar_width = 18;
        sidebar_start_collapsed = true;
        toast.delivery = "system";
      };

      theme.name = if pkgs.stdenv.hostPlatform.isLinux then "terminal" else "catppuccin";
    };
  };
}
