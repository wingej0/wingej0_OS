# System-wide theme, via Stylix (nix-community.github.io/stylix).
#
# One base16 scheme colors GTK, libadwaita, Qt, kitty and the GNOME Shell on
# both hosts. To try another theme, change `scheme` below and rebuild:
#   ls $(nix build --no-link --print-out-paths nixpkgs#base16-schemes)/share/themes
{
  config,
  inputs,
  pkgs,
  ...
}:
let
  scheme = "flexoki-dark";

  # Which base16 slot is the desktop accent: GTK/libadwaita, the GNOME Shell
  # and folder icons. Stylix uses base0D (blue) by default; base0C is Flexoki
  # cyan (#3AA99F), the accent used everywhere else in this config (Qtile,
  # rofi, dunst, COSMIC, the accent portal).
  accent = "base0C";
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  stylix = {
    enable = true;
    # Stylix master still says 26.11 while unstable is 27.05; both are rolling
    # and locked together, so skip the version-mismatch warning.
    enableReleaseChecks = false;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/${scheme}.yaml";
    polarity = "dark";

    # Was home.pointerCursor in home/system/gtk.nix
    cursor = {
      # Adds the SVG cursors that GNOME Shell 51+ needs
      package = pkgs.callPackage ../pkgs/bibata-cursors-scalable.nix { };
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    # Was gtk.font (home/system/gtk.nix) and programs.kitty.font
    fonts = {
      sansSerif = {
        package = pkgs.nerd-fonts.fira-code;
        name = "FiraCode Nerd Font";
      };
      monospace = {
        package = pkgs.nerd-fonts.fira-code;
        name = "FiraCode Nerd Font";
      };
      sizes = {
        applications = 11;
        terminal = 10;
      };
    };

    # Was background_opacity in home/programs/kitty.nix
    opacity.terminal = 0.8;

    # Papirus, with folders recolored to the exact accent (pkgs/papirus-accent.nix),
    # so they follow the scheme. Replaces papirus-maia-icon-theme.
    icons = {
      enable = true;
      package = pkgs.callPackage ../pkgs/papirus-accent.nix {
        accent = config.lib.stylix.colors.withHashtag.${accent};
      };
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };
  };

  home-manager.sharedModules = [
    (
      { config, ... }:
      let
        colors = config.lib.stylix.colors;
        hex = "#${colors.${accent}}";
      in
      {
        # Exact accent for GTK and libadwaita apps. Both the old named colors
        # and the libadwaita 1.6+ variables, appended after Stylix's own CSS.
        stylix.targets.gtk.extraCss = ''
          @define-color accent_color ${hex};
          @define-color accent_bg_color ${hex};
          @define-color accent_fg_color #${colors.base00};

          :root {
            --accent-bg-color: ${hex};
            --accent-fg-color: #${colors.base00};
            --accent-color: oklab(from var(--accent-bg-color) var(--standalone-color-oklab));
          }
        '';

        # The GNOME Shell theme reads its accent from base0D, so swap the
        # accent into that slot for the shell only (kitty etc. keep blue).
        stylix.targets.gnome.colors.override = colors.override {
          base0D = colors.${accent};
        };

        # These are themed by hand in home/desktops/qtile/theme.nix, from
        # home/desktops/qtile/colors.nix.
        stylix.targets = {
          rofi.enable = false;
          dunst.enable = false;
          swaylock.enable = false;
        };
      }
    )
  ];
}
