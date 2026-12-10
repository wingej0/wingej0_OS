{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # TEMP: Mailspring pinned here; its window renderer crashes (SIGTRAP) on
    # electron 44.11.5 (nixpkgs e713fda). Remove once a newer electron fixes it.
    nixpkgs-mailspring.url = "github:nixos/nixpkgs/2786a2a72088ecf32aea5b3ec52099e6a7cff78f";

    # TEMP: Discord pinned to the last nixpkgs where it started (1.0.168).
    # 1.0.171 (nixpkgs c555305) crashes with "Cannot find module
    # 'discord_desktop_core'" even though its wrapper stages the modules.
    nixpkgs-discord.url = "github:nixos/nixpkgs/e713fda5ec9fad59317d86214b1ee646a11896ea";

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

    # Hardware profiles (Apple T2 kernel + drivers for the MacBook Air)
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # Private repo holding Apple's Wi-Fi/Bluetooth firmware for the MacBook Air.
    # See install-macbook-air.md, step 4.2.
    t2-firmware = {
      url = "git+https://github.com/wingej0/t2-firmware";
      flake = false;
    };

    # System-wide theming (colors, fonts, cursor) from one base16 scheme.
    # See modules/theme.nix.
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      mkHost =
        {
          hostname,
          desktop,
          username ? "wingej0",
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              username
              hostname
              desktop
              ;
          };
          modules = [ ./hosts/${hostname} ];
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      nixosConfigurations = {
        darter-pro = mkHost {
          hostname = "darter-pro";
          desktop = "cosmic";
        };
        macbook-air = mkHost {
          hostname = "macbook-air";
          desktop = "gnome";
        };
      };
    };
}
