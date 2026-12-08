{ ... }:
{
  imports = [
    ./interface.nix
    ./keybindings.nix
    ./remote-desktop.nix
    ./shell.nix
  ];

  # The theme, icons, font, cursor and colors are written to dconf by Stylix
  # (modules/theme.nix), so they aren't repeated here.
  dconf.enable = true;
}
