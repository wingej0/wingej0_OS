# Sidra's custom colour theme, from the Stylix scheme and the theme accent
# (modules/theme.nix), so Sidra matches the desktop. Sidra watches this file
# and reloads it live; pick Settings > Style > Custom Theme once.
# Slots: https://github.com/wimpysworld/sidra/wiki/Custom-Themes
{ config, osConfig, ... }:
let
  c = config.lib.stylix.colors.withHashtag;
  inherit (osConfig.theme) accent;
in
{
  # Only "dark" is given, so Sidra uses it whatever the system light/dark
  # preference says; the scheme itself decides light or dark.
  xdg.configFile."Sidra/custom-theme.json".text = builtins.toJSON {
    dark = {
      base = c.base00; # page background
      mantle = c.base01; # shelves, player, materials
      crust = c.base01; # footer, deepest shadows
      surface0 = c.base02; # LCD, tracklist rows
      surface1 = c.base02; # scrollbar, selections
      surface2 = c.base03; # borders, dividers
      overlay = c.base03; # tertiary text
      text = c.base05; # primary text
      subtext1 = c.base04; # secondary text
      subtext0 = c.base04; # emphasised secondary text
      inherit accent; # brand, selection, scrubber, buttons
      accentHover = accent;
    };
  };
}
