{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # TEMP: Mailspring pinned here; its window renderer crashes (SIGTRAP) on
    # electron 44.11.5 (nixpkgs e713fda). Remove once a newer electron fixes it.
    nixpkgs-mailspring.url = "github:nixos/nixpkgs/2786a2a72088ecf32aea5b3ec52099e6a7cff78f";

    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Cosmic Applets
    cosmic-applets-collection.url = "github:wingej0/ext-cosmic-applets-flake";

    # Cosmic Manager
    cosmic-manager = {
      url = "github:HeitorAugustoLN/cosmic-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Sidra Music Player
    sidra = {
      url = "github:wimpysworld/sidra";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Flexoki GTK Theme
    flexoki = {
      url = "github:kepano/flexoki";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      nixosConfigurations = {
        darter-pro = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
            username = "wingej0";
            hostname = "darter-pro";
            desktop = "gnome";
          };
          modules = [
            ./hosts
          ];
        };
      };
    };
}
