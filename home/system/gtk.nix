{
  config,
  ...
}:
{
  # The GTK theme, colors, font, icons and cursor come from Stylix
  # (modules/theme.nix).

  # Also set the cursor through systemd (~/.config/environment.d), so desktops
  # that don't load the shell profile, like COSMIC, still pick it up
  systemd.user.sessionVariables = {
    XCURSOR_THEME = config.home.pointerCursor.name;
    XCURSOR_SIZE = toString config.home.pointerCursor.size;
  };

  gtk = {
    enable = true;
    gtk3 = {
      extraConfig = {
        gtk-application-prefer-dark-theme = if config.stylix.polarity == "dark" then 1 else 0;
      };
    };
  };
}
