{ pkgs, ... }:

{
  home.backupFileExtension = "backup";
  home.homeDirectory = "/home/aidan";

  imports = [
    ../nix/common.nix
    ../nix/desktop.nix
    ../nix/mango.nix
    ../nix/noctalia.nix
    ../nix/umbriel.nix
  ];

  nixpkgs.config.allowUnfree = true;
  home.packages = with pkgs; [
    gimp3
    wl-clipboard
    sqlite
    swaylock
  ];

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  programs.home-manager.enable = true;
}
