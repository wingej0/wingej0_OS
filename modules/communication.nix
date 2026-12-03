{ config, pkgs, inputs, ... }:
{
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    telegram-desktop
    discord
    # TEMP pin (see nixpkgs-mailspring in flake.nix): electron 44.11.5 crashes it
    inputs.nixpkgs-mailspring.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mailspring
    mattermost-desktop
    caprine
    zoom-us
    remmina
  ];
}
