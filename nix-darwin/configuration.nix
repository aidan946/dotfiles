{ self, pkgs, ... }:
{

  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    beam28Packages.rebar3
  ];

  system.primaryUser = "aidan";
  users.users.aidan = {
    home = "/Users/aidan";
  };

  system.defaults = {
    dock.autohide = true;
    finder.FXPreferredViewStyle = "clmv";
    NSGlobalDomain.AppleInterfaceStyle = "Dark";
    NSGlobalDomain.KeyRepeat = 2;
    NSGlobalDomain.InitialKeyRepeat = 15;
  };

  nix.settings.experimental-features = "nix-command flakes";
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6;
  nixpkgs.hostPlatform = "aarch64-darwin";

}
