{
  pkgs,
  inputs,
  ...
}:

{
  home.homeDirectory = "/home/aidan";

  imports = [ ../nix/common.nix ];

  home.packages = with pkgs; [
    gimp3
    wl-clipboard
    sqlite
    mise
    nodejs
    bun
    odin
    ruby
    fuzzel
    swaylock
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    kdePackages.isoimagewriter
  ];

  programs.noctalia = {
    enable = true;
  };

  programs.home-manager.enable = true;
}
