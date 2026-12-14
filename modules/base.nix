{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    htop
    acpi
    killall
    veracrypt
    gparted
    eza
    # bat, btop and yazi: home/programs/cli.nix (themed by Stylix)
    ripgrep
    dust
    rclone
    popsicle
    file-roller
  ];
}
