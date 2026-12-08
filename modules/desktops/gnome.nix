{ config, pkgs, ... }:
let
  # Blur my Shell's blurred-menu styles (loaded ahead of the shell theme) color
  # checked quick toggles with -st-accent-color, the shell's preset accent, and
  # hard-code GNOME blue (#3584E4, #4B92E7) for the calendar's today and the
  # on-screen keyboard. Swap in the exact theme accent (modules/theme.nix).
  blur-my-shell = pkgs.gnomeExtensions.blur-my-shell.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      find $out -name '*.css' -exec sed -i \
        -e 's/-st-accent-fg-color/${config.theme.accentFg}/g' \
        -e 's/-st-accent-color/${config.theme.accent}/g' \
        -e 's/#3584e4/${config.theme.accent}/gI' \
        -e 's/#4b92e7/${config.theme.accent}/gI' {} +
    '';
  });
in
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Keep the core GNOME apps, but skip the intro tour and help docs
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
  ];

  environment.systemPackages = with pkgs; [
    gnome-tweaks

    # Gnome extensions, enabled in home/desktops/gnome/shell.nix
    gnomeExtensions.dash-to-dock
    gnomeExtensions.appindicator
    blur-my-shell # recolored, see above
    gnomeExtensions.caffeine
    gnomeExtensions.clipboard-indicator
    gnomeExtensions.alphabetical-app-grid
    gnomeExtensions.tiling-assistant
  ];
}
