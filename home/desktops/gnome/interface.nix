{ ... }:
{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      # color-scheme and the exact accent color come from Stylix
      # (modules/theme.nix)
      show-battery-percentage = true;
      enable-hot-corners = false;
      clock-format = "12h";
      clock-show-weekday = true;
      clock-show-date = true;
    };

    "org/gnome/desktop/peripherals/touchpad" = {
      tap-to-click = true;
    };

    "org/gnome/mutter" = {
      dynamic-workspaces = true;
      workspaces-only-on-primary = true;
    };
  };
}
