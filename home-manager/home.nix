{ pkgs, ... }:

{
  home.backupFileExtension = "backup";
  home.homeDirectory = "/home/aidan";

  imports = [
    ../nix/common.nix
    ../nix/mango.nix
    ../nix/wallpaper-collections.nix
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

  programs.home-manager.enable = true;
}
