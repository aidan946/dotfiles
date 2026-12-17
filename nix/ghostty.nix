{ ... }:

{
  programs.ghostty = {
    enable = true;
    package = null;
    systemd.enable = false;
    settings = {
      font-family = "Monaspace Neon Frozen";
      font-family-italic = "Monaspace Radon Frozen";
      font-family-bold-italic = "Monaspace Radon Frozen";
      font-style = "Regular";
      font-size = 15;

      # background-opacity = 0.9;
      # background-blur-radius = 32;

      window-padding-x = 8;
      window-padding-y = 8;

      shell-integration-features = "ssh-env";

      keybind = [
        "global:cmd+grave_accent=toggle_quick_terminal"
        "shift+enter=text:\n"
      ];

    };
  };
}
