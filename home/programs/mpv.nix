# mpv through Home Manager so Stylix can style its on-screen display
# (modules/theme.nix). Moved from environment.systemPackages in modules/media.nix.
{ ... }:
{
  programs.mpv.enable = true;
}
