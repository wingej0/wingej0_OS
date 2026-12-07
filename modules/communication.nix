{ config, pkgs, inputs, ... }:
{
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    telegram-desktop
    # TEMP pin (see nixpkgs-discord in flake.nix): 1.0.171 can't find its modules
    # (imported rather than legacyPackages so allowUnfree applies; Discord is unfree)
    (import inputs.nixpkgs-discord {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    }).discord
    # TEMP pin (see nixpkgs-mailspring in flake.nix): electron 44.11.5 crashes it
    inputs.nixpkgs-mailspring.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mailspring
    mattermost-desktop
    caprine
    zoom-us
    remmina
  ];
}
