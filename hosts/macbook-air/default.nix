{ inputs, ... }:
{
  imports = [
    inputs.nixos-hardware.nixosModules.apple-t2
    ./configuration.nix
    ./firmware.nix
    ./boot-menu.nix
    ./accounts.nix
    ./kids.nix
    ../../modules/system.nix
    ../../modules/base.nix
    ../../modules/ai.nix
    ../../modules/browsers.nix
    ../../modules/communication.nix
    ../../modules/development.nix
    ../../modules/fonts.nix
    ../../modules/theme.nix
    ../../modules/games.nix
    ../../modules/media.nix
    ../../modules/office.nix
    ../../modules/shells.nix
    ../../modules/virtualization.nix
    ../../modules/vpn.nix
    ../../modules/users.nix
    ../../modules/desktops
    # Left out on purpose: system76 (Darter Pro hardware)
  ];
}
