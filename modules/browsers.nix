{ config, pkgs, ... }:
{
  # Install firefox.
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    brave
    # Chrome only talks to the GNOME keyring on desktops it recognizes. Under
    # Qtile it asks the portal for org.freedesktop.portal.Secret, which isn't
    # there, and never opens a window. Point it at libsecret directly (same as
    # pkgs/claude-desktop.nix); a no-op on GNOME, where this is the default.
    (google-chrome.override {
      commandLineArgs = "--password-store=gnome-libsecret";
    })
  ];
}
