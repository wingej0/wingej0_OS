{ lib, cosmicLib, ... }:
let
  inherit (cosmicLib.cosmic) mkRON;

  enum = mkRON "enum";
  plugins = mkRON "optional";
  wings =
    start: end:
    mkRON "optional" (
      mkRON "tuple" [
        start
        end
      ]
    );
in
{
  # Only the identity of each panel and what differs from COSMIC's defaults is
  # declared. autohide is set separately below: cosmic-manager's option still
  # uses the old struct schema, so it can't express COSMIC's current enum.
  wayland.desktopManager.cosmic.panels = [
    {
      name = "Panel";
      anchor = enum "Top";
      anchor_gap = true;
      expand_to_edges = true;
      size = enum "XS";
      margin = 4;
      opacity = 0.7;
      plugins_wings =
        wings
          [
            "com.system76.CosmicAppletWorkspaces"
          ]
          [
            "com.system76.CosmicAppletStatusArea"
            "io.github.cosmic_utils.cosmic-ext-applet-clipboard-manager"
            "net.tropicbliss.CosmicExtAppletCaffeine"
            "com.system76.CosmicAppletTiling"
            "com.system76.CosmicAppletAudio"
            "com.system76.CosmicAppletBluetooth"
            "com.system76.CosmicAppletNetwork"
            "com.system76.CosmicAppletBattery"
            "com.system76.CosmicAppletPower"
          ];
      plugins_center = plugins [
        "com.system76.CosmicAppletNotifications"
        "com.system76.CosmicAppletTime"
        "io.github.cosmic_utils.weather-applet"
      ];
    }
    {
      name = "Dock";
      anchor = enum "Left";
      anchor_gap = true;
      expand_to_edges = false;
      exclusive_zone = false;
      size = enum "XS";
      margin = 4;
      padding = 0;
      border_radius = 0;
      opacity = 0.7;
      plugins_wings = wings [ ] [ ];
      plugins_center = plugins [
        "com.system76.CosmicAppList"
        "com.system76.CosmicAppletMinimize"
      ];
    }
  ];

  # Dock hides when a window overlaps it. mkForce overrides the null that the
  # panels option above passes for autohide.
  wayland.desktopManager.cosmic.configFile."com.system76.CosmicPanel.Dock".entries.autohide =
    lib.mkForce (enum "OnOverlap");

  # cosmic-panel reloads its own config; the forced restart only adds flicker.
  home.activation.restartCosmicPanel = lib.mkForce "";
}
