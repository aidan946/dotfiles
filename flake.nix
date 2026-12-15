{
  description = "Aidan’s Linux, NixOS and macOS configurations";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      noctalia,
      ...
    }:
    let
      mkHome =
        profile:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          modules = [
            ./home-manager/home.nix
            profile
          ];
        };
      laptop = mkHome ./home-manager/laptop.nix;
      desktop = mkHome ./home-manager/desktop.nix;
      integrated = home: {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          users.aidan = import home;
        };
      };
    in
    {
      homeConfigurations = {
        "aidan@aidan-linux-laptop" = laptop;
        "aidan@aidan-linux-desktop" = desktop;
        "aidan@laptop" = laptop;
        "aidan@desktop" = desktop;
        aidan = laptop; # Preserve the existing standalone laptop command.
      };

      darwinConfigurations.aidan = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit self; };
        modules = [
          ./nix-darwin/configuration.nix
          home-manager.darwinModules.home-manager
          (integrated ./nix-darwin/home.nix)
        ];
      };

      nixosConfigurations.aidan-nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./nixos/configuration.nix
          home-manager.nixosModules.home-manager
          (integrated ./nixos/home.nix)
          {
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.sharedModules = [
              noctalia.homeModules.default
            ];
          }
        ];
      };
    };
}
