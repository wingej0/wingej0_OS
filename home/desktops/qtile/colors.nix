# Qtile's palette: the Stylix scheme's colors (modules/theme.nix) under the
# names the Qtile config uses. theme.nix also writes it to
# ~/.config/qtile-theme/colors.json for config/modules/colors.py.
{
  colors, # config.lib.stylix.colors
  accent, # osConfig.theme.accent, "#rrggbb"
  accent2, # osConfig.theme.accent2, "#rrggbb"
}:
let
  c = colors.withHashtag;
in
{
  # Base tones, darkest to lightest
  bg = c.base00;
  bg2 = c.base01;
  ui = c.base02;
  tx3 = c.base03;
  tx2 = c.base04;
  tx = c.base05;

  # The theme's signature colors (modules/theme.nix): accent for borders,
  # selections, highlights; accent2 as a secondary
  inherit accent accent2;

  # Hues
  red = c.base08;
  orange = c.base09;
  yellow = c.base0A;
  green = c.base0B;
  cyan = c.base0C;
  blue = c.base0D;
  purple = c.base0E;
  magenta = c.base0F;
}
