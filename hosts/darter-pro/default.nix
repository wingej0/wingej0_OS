{ pkgs, ... }:
{
  imports = [
    ./configuration.nix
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
    ../../modules/system76.nix
    ../../modules/virtualization.nix
    ../../modules/vpn.nix
    ../../modules/users.nix
    ../../modules/desktops
  ];

  # Kernel (host-specific: the MacBook Air needs the patched T2 kernel)
  boot.kernelPackages = pkgs.linuxPackages_zen;

  # Set default sleep state to deep sleep
  boot.kernelParams = [ "mem_sleep_default=deep" ];
}
