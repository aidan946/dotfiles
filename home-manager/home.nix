{ pkgs, lib, inputs, ... }:

{
  home.homeDirectory = "/home/aidan";

  imports = [
    ../nix/common.nix
    ../nix/mango.nix
    ../nix/noctalia.nix
    ../nix/umbriel.nix
  ];

  nixpkgs.config.allowUnfree = true;
  home.packages = with pkgs; [
    libyaml
    gimp3
    wl-clipboard
    sqlite
    swaylock
  ];

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
    # GTK apps (Emacs) read these instead of the compositor's repeat settings
    "org/gnome/desktop/peripherals/keyboard" = {
      delay = lib.hm.gvariant.mkUint32 200;
      repeat-interval = lib.hm.gvariant.mkUint32 25;
    };
  };

  programs.home-manager.enable = true;
}
