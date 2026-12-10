# Look of the GRUB menu: large text for the Retina screen, in the theme's colors.
# GRUB itself is set up in configuration.nix, which kids mode shares. This file is
# only for the normal system, which is the one that writes the menu.
{ config, pkgs, ... }:
let
  inherit (config.theme) accent accentFg;
  colors = config.lib.stylix.colors.withHashtag;
  font = config.stylix.fonts.monospace;

  # GRUB can't scale text, so each size is its own font
  menuSize = 52;
  smallSize = 32;

  theme =
    pkgs.runCommand "macbook-air-grub-theme"
      {
        nativeBuildInputs = with pkgs; [
          fontconfig
          grub2
          imagemagick
        ];
        FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ font.package ]; };
        themeTxt = ''
          title-text: ""
          desktop-color: "${colors.base00}"
          terminal-font: "Small Regular ${toString smallSize}"

          + boot_menu {
            left = 10%
            top = 32%
            width = 80%
            height = 42%
            item_font = "Menu Regular ${toString menuSize}"
            item_color = "${colors.base05}"
            selected_item_color = "${accentFg}"
            selected_item_pixmap_style = "selected_*.png"
            item_height = 110
            item_padding = 0
            item_spacing = 20
            icon_width = 0
            icon_height = 0
            item_icon_space = 36
            scrollbar = false
          }

          + label {
            id = "__timeout__"
            left = 0
            top = 80%
            width = 100%
            align = "center"
            font = "Small Regular ${toString smallSize}"
            color = "${accent}"
            text = "Starting in %d seconds"
          }
        '';
        passAsFile = [ "themeTxt" ];
      }
      ''
        mkdir $out
        cp $themeTxtPath $out/theme.txt
        ttf=$(fc-match "${font.name}" --format=%{file})
        grub-mkfont --range 0x20-0x7E --name Menu --size ${toString menuSize} --output $out/menu.pf2 "$ttf"
        grub-mkfont --range 0x20-0x7E --name Small --size ${toString smallSize} --output $out/small.pf2 "$ttf"
        magick -size 8x8 'xc:${accent}' png32:$out/selected_c.png
      '';
in
{
  # Stylix's own GRUB theme uses the 11pt app font: too small here
  stylix.targets.grub.enable = false;

  boot.loader.grub = {
    inherit theme;
    splashImage = null;
  };
}
