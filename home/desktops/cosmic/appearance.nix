{
  config,
  osConfig,
  lib,
  cosmicLib,
  ...
}:
let
  # Colors and fonts come from Stylix (modules/theme.nix); the accent is the
  # theme accent shared with GTK, the GNOME Shell and the folder icons.
  c = config.lib.stylix.colors.withHashtag;
  inherit (config.stylix) polarity fonts;

  inherit (cosmicLib.cosmic) mkRON;

  # cosmic-manager wants colors as 0.0-1.0 floats, so convert from hex here.
  # Rounding to the 6 decimals toString prints avoids Nix's
  # "imprecise conversion" warnings.
  hexToRgb =
    hex:
    let
      round6 = x: builtins.floor (x * 1000000 + 0.5) / 1000000.0;
      channel = i: round6 (lib.fromHexString (builtins.substring i 2 (lib.removePrefix "#" hex)) / 255.0);
    in
    {
      red = channel 0;
      green = channel 2;
      blue = channel 4;
    };

  color = hex: mkRON "optional" (hexToRgb hex);
  colorWithAlpha = hex: mkRON "optional" (hexToRgb hex // { alpha = 1.0; });

  radius =
    r:
    mkRON "tuple" [
      r
      r
      r
      r
    ];

  # Frosted glass (Settings > Desktop > Appearance > Style). glassOpacity is
  # the "Glass opacity" slider, 0.0-1.0: Settings shifts every level of
  # COSMIC's default alpha map by (slider - 0.5) / 0.5 * 0.6 below the middle
  # and * 0.1 above it. 0.0 is the most transparent; the Glassy preset is 3/14
  # and the Frosted preset 0.5.
  glassOpacity = 0.1;
  round6 = x: builtins.floor (x * 1000000 + 0.5) / 1000000.0;
  glassOffset = (glassOpacity - 0.5) / 0.5 * (if glassOpacity < 0.5 then 0.6 else 0.1);
  glassAlphaMap = lib.mapAttrs (_: a: round6 (a + glassOffset)) {
    extremely_low = 0.9;
    extremely_low_2 = 0.87692;
    very_low = 0.85385;
    very_low_2 = 0.83076;
    low = 0.80769;
    low_2 = 0.78461;
    medium = 0.76154;
    medium_2 = 0.73846;
    high = 0.71538;
    high_2 = 0.69231;
    very_high = 0.66023;
    very_high_2 = 0.64615;
    extremely_high = 0.62308;
    extremely_high_2 = 0.6;
  };

  font = family: {
    inherit family;
    weight = mkRON "enum" "Normal";
    stretch = mkRON "enum" "Normal";
    style = mkRON "enum" "Normal";
  };
in
{
  wayland.desktopManager.cosmic.appearance = {
    theme = {
      mode = polarity;

      ${polarity} = {
        accent = color osConfig.theme.accent;
        bg_color = colorWithAlpha c.base00;
        neutral_tint = color c.base01;
        text_tint = color c.base05;

        active_hint = 2;
        gaps = mkRON "tuple" [
          0
          15
        ];
        # COSMIC's "Round" style
        corner_radii = {
          radius_0 = radius 0.0;
          radius_xs = radius 4.0;
          radius_s = radius 8.0;
          radius_m = radius 16.0;
          radius_l = radius 32.0;
          radius_xl = radius 160.0;
        };

        # Frosted glass: very transparent with a light frost. "Frosted
        # thickness" slider: ExtremelyLow, ExtremelyLow2, VeryLow, VeryLow2,
        # Low, Low2, Medium, ... up to ExtremelyHigh2.
        frosted = mkRON "enum" "VeryLow2";
        alpha_map = glassAlphaMap;
        frosted_panel = true;
        frosted_applets = true;
        frosted_system_interface = true;
        frosted_windows = true;
        frosted_maximized_apps = false;
      };
    };

    toolkit = {
      # Off: COSMIC would replace Stylix's gtk.css (renaming it to gtk.css.bak)
      # and write its own Qt/KDE colors. Stylix themes GTK and Qt instead, with
      # the same colors.
      apply_theme_global = false;
      icon_theme = config.gtk.iconTheme.name;
      interface_font = font fonts.sansSerif.name;
      monospace_font = font fonts.monospace.name;
    };
  };
}
