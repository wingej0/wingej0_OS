# Qtile's palette, derived from the Stylix scheme (modules/theme.nix). The
# names are Flexoki's roles; with flexoki-dark the base tones come out as
# Flexoki's own. theme.nix also writes this to ~/.config/qtile-theme/colors.json
# for config/modules/colors.py.
#
# base16 has one tone per hue, so the in-between UI greys and the darker
# accent shades are mixed here: ui2/ui3 between base02 and base03, and each
# *_dark is the color pulled 30% toward the background.
{
  lib,
  colors, # config.lib.stylix.colors
  accent, # osConfig.theme.accent, "#rrggbb"
}:
let
  c = colors.withHashtag;

  rgb = hex: map (i: lib.fromHexString (builtins.substring i 2 (lib.removePrefix "#" hex))) [ 0 2 4 ];
  toHex =
    channels:
    "#" + lib.concatMapStrings (n: lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString n))) channels;
  # a -> b by t (0..1)
  mix =
    a: b: t:
    toHex (lib.zipListsWith (x: y: builtins.floor (x + (y - x) * t + 0.5)) (rgb a) (rgb b));
  dark = color: mix color c.base00 0.3;
in
{
  # Base tones
  bg = c.base00;
  bg2 = c.base01;
  ui = c.base02;
  ui2 = mix c.base02 c.base03 0.25;
  ui3 = mix c.base02 c.base03 0.5;
  tx3 = c.base03;
  tx2 = c.base04;
  tx = c.base05;

  # The desktop accent (borders, selections, highlights)
  accent = accent;
  accent_dark = dark accent;

  # Hues (for dark backgrounds)
  red = c.base08;
  orange = c.base09;
  yellow = c.base0A;
  green = c.base0B;
  cyan = c.base0C;
  blue = c.base0D;
  purple = c.base0E;
  magenta = c.base0F;

  # Darker shades
  red_dark = dark c.base08;
  orange_dark = dark c.base09;
  yellow_dark = dark c.base0A;
  green_dark = dark c.base0B;
  cyan_dark = dark c.base0C;
  blue_dark = dark c.base0D;
  purple_dark = dark c.base0E;
  magenta_dark = dark c.base0F;
}
