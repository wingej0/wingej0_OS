# System-wide theme, via Stylix (nix-community.github.io/stylix).
#
# One base16 scheme colors GTK, libadwaita, Qt, kitty, the GNOME Shell, COSMIC
# and Qtile on both hosts. To switch theme, set `scheme` to one of `themes`
# below and rebuild. To add a theme, give it an entry there; the scheme names
# are the files in:
#   ls $(nix build --no-link --print-out-paths nixpkgs#base16-schemes)/share/themes
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  scheme = "gruvbox-dark-medium";

  # Each theme's light/dark polarity and its signature colors, as base16
  # slots. The slots don't mean the same hue in every scheme (in Rose Pine
  # base0A is rose and base0E gold), so they're picked per theme.
  #   accent:  borders, selections, the GTK/libadwaita, GNOME Shell and COSMIC
  #            accent, folder icons, Qtile's launcher and clock
  #   accent2: secondary color, Qtile's layout and flake-age pills
  themes = {
    flexoki-dark = { polarity = "dark"; accent = "base0C"; accent2 = "base09"; }; # cyan, orange
    flexoki-light = { polarity = "light"; accent = "base0C"; accent2 = "base09"; };
    gruvbox-dark-medium = { polarity = "dark"; accent = "base0A"; accent2 = "base09"; }; # yellow, orange
    gruvbox-light-medium = { polarity = "light"; accent = "base09"; accent2 = "base0D"; }; # orange, blue (yellow is too pale on cream)
    catppuccin-mocha = { polarity = "dark"; accent = "base0E"; accent2 = "base09"; }; # mauve, peach
    catppuccin-latte = { polarity = "light"; accent = "base0E"; accent2 = "base0D"; }; # mauve, blue (peach is too pale on white)
    nord = { polarity = "dark"; accent = "base0C"; accent2 = "base0D"; }; # frost cyan, frost blue
    rose-pine = { polarity = "dark"; accent = "base0A"; accent2 = "base0D"; }; # rose, iris
    rose-pine-moon = { polarity = "dark"; accent = "base0A"; accent2 = "base0D"; };
    tokyo-night-dark = { polarity = "dark"; accent = "base0E"; accent2 = "base0D"; }; # purple, cyan-blue
    everforest = { polarity = "dark"; accent = "base0B"; accent2 = "base0A"; }; # green, yellow
    kanagawa = { polarity = "dark"; accent = "base0D"; accent2 = "base09"; }; # crystal blue, autumn orange
    dracula = { polarity = "dark"; accent = "base0F"; accent2 = "base0E"; }; # purple, pink
    solarized-dark = { polarity = "dark"; accent = "base0D"; accent2 = "base0A"; }; # blue, yellow
  };

  theme = themes.${scheme};
  inherit (theme) accent;
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  # The exact accent colors, for other modules that need to recolor something
  # (Blur my Shell in modules/desktops/gnome.nix, Qtile, COSMIC, the portal)
  options.theme = {
    accent = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = config.lib.stylix.colors.withHashtag.${accent};
      description = "The desktop accent color, as #rrggbb.";
    };
    accent2 = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = config.lib.stylix.colors.withHashtag.${theme.accent2};
      description = "The secondary accent color, as #rrggbb.";
    };
    accentFg = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = config.lib.stylix.colors.withHashtag.base00;
      description = "Text color on top of the accent, as #rrggbb.";
    };
  };

  config = {

    stylix = {
      enable = true;
      # Stylix master still says 26.11 while unstable is 27.05; both are rolling
      # and locked together, so skip the version-mismatch warning.
      enableReleaseChecks = false;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/${scheme}.yaml";
      inherit (theme) polarity;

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
        { config, lib, ... }:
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

          # Some shell widgets (quick settings toggles, switches, sliders, OSDs)
          # skip that and use -st-accent-color, which GNOME Shell fills in at
          # runtime from the accent-color preset (blue, teal, ...). Copy
          # Stylix's shell theme with those placeholders set to the exact
          # accent, and load the copy instead.
          xdg.dataFile."themes/Stylix-accent/gnome-shell/gnome-shell.css" =
            lib.mkIf config.stylix.targets.gnome.enable
              {
                source =
                  pkgs.runCommandLocal "gnome-shell-accent.css" { }
                    ''
                      sed -e 's/-st-accent-fg-color/#${colors.base00}/g' \
                          -e 's/-st-accent-color/${hex}/g' \
                          ${config.xdg.dataFile."themes/Stylix/gnome-shell/gnome-shell.css".source} > $out
                    '';
                # Reload the theme if the shell is running (as Stylix does for its
                # own copy), without failing activation when the extension hasn't
                # been loaded yet, e.g. on the switch that first installs it.
                onChange = ''
                  ext=user-theme@gnome-shell-extensions.gcampax.github.com
                  bin=/run/current-system/sw/bin/gnome-extensions
                  if [ -x "$bin" ]; then
                    "$bin" disable "$ext" 2>/dev/null || true
                    "$bin" enable "$ext" 2>/dev/null || true
                  fi
                '';
              };
          dconf.settings."org/gnome/shell/extensions/user-theme".name = lib.mkIf config.stylix.targets.gnome.enable (
            lib.mkForce "Stylix-accent"
          );

          # COSMIC's "apply theme to other toolkits" leaves gtk.css as a symlink
          # to its own stylesheet, and Home Manager won't back up a symlink it
          # doesn't own, so replace it outright.
          xdg.configFile = lib.mkIf config.stylix.targets.gtk.enable {
            "gtk-3.0/gtk.css".force = true;
            "gtk-4.0/gtk.css".force = true;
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
  };
}
