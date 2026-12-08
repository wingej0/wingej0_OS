{ ... }:
{
  programs.kitty = {
    enable = true;

    # Font, size, colors and opacity come from Stylix (modules/theme.nix)

    # Adds kitty's shell integration to .zshrc
    shellIntegration.enableZshIntegration = true;

    settings = {
      bold_font = "FiraCode Nerd Font Bold";
      italic_font = "FiraCode Nerd Font Italic";
      bold_italic_font = "FiraCode Nerd Font Bold Italic";

      # Window
      window_padding_width = 10;
      hide_window_decorations = "titlebar-only";
      draw_minimal_borders = true;
      window_border_width = 0;

      # Cursor
      cursor_shape = "block";
      cursor_blink_interval = 1;

      # Scrollback
      scrollback_lines = 3000;

      # Terminal features
      copy_on_select = true;
      strip_trailing_spaces = "smart";

      # Tabs
      tab_bar_style = "powerline";
      tab_bar_align = "left";
    };

    keybindings = {
      "ctrl+shift+n" = "new_window";
      "ctrl+shift+t" = "new_tab";
      "ctrl+plus" = "change_font_size all +1.0";
      "ctrl+minus" = "change_font_size all -1.0";
      "ctrl+0" = "change_font_size all 0";
    };
  };
}
