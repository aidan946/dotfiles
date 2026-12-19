{
  description = "Aidan’s Linux and macOS configurations";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      umbriel,
      ...
    }:
    let
      mkHome =
        profile:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          modules = [
            umbriel.homeModules.default
            ./home-manager/home.nix
            profile
          ];
        };
    in
    {
      # Named user@hostname so a bare `home-manager switch --flake ~/dotfiles` picks the right one.
      homeConfigurations = {
        "aidan@aidan-linux-laptop" = mkHome ./home-manager/laptop.nix;
        "aidan@aidan-linux-desktop" = mkHome ./home-manager/desktop.nix;
      };

      darwinConfigurations.aidan = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit self; };
        modules = [
          ./nix-darwin/configuration.nix
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              users.aidan = import ./nix-darwin/home.nix;
            };
          }
        ];
      };
    };
}
