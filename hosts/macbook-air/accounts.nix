# The kids' account. Imported by both the normal system and the kids
# specialisation (kids.nix): NixOS removes accounts, passwords included, that the
# running system doesn't declare, so it has to exist in both.
{ pkgs, ... }:
{
  users.users.kids = {
    isNormalUser = true;
    description = "Kids";
    extraGroups = [ "networkmanager" ]; # no wheel: no sudo
    shell = pkgs.bashInteractive; # shells.nix makes zsh the default
  };
}
