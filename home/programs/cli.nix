# Terminal tools configured through Home Manager so Stylix can color them
# (modules/theme.nix). Moved from environment.systemPackages in modules/base.nix.
{ ... }:
{
  programs.bat.enable = true;
  programs.btop.enable = true;
  programs.yazi = {
    enable = true;
    # Keep `yazi` as the command; the `y` wrapper (cd on exit) is opt-in
    enableZshIntegration = false;
  };
}
