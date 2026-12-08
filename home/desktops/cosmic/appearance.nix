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
        corner_radii = {
          radius_0 = radius 0.0;
          radius_xs = radius 2.0;
          radius_s = radius 2.0;
          radius_m = radius 2.0;
          radius_l = radius 2.0;
          radius_xl = radius 2.0;
        };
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
