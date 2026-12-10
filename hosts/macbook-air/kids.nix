# Kids mode: a second boot menu entry, "NixOS - Kids", running Cinnamon with its
# own app list. The normal GNOME system stays the default entry.
#
# inheritParentConfig = false means nothing carries over from default.nix:
# only what's imported or listed here is installed. Stylix (theme.nix) and Home
# Manager (users.nix) are left out on purpose, so Cinnamon keeps its stock look.
#
# Deploy while the Air is booted into the normal system: a `switch` in kids mode
# activates the GNOME system in the middle of the session.
{ inputs, ... }:
{
  specialisation.kids = {
    inheritParentConfig = false;
    configuration =
      { pkgs, username, ... }:
      {
        imports = [
          # Same hardware setup as the normal system
          inputs.nixos-hardware.nixosModules.apple-t2
          ./configuration.nix
          ./firmware.nix

          ./accounts.nix
          ../../modules/system.nix
          ../../modules/fonts.nix
          ../../modules/browsers.nix
          ../../modules/games.nix
        ];

        # Boot menu: "NixOS - Kids"
        boot.loader.grub.configurationName = "Kids";

        # Cinnamon, with its usual LightDM login screen
        services.xserver.enable = true;
        services.xserver.excludePackages = [ pkgs.xterm ];
        services.xserver.desktopManager.cinnamon.enable = true;
        services.displayManager.defaultSession = "cinnamon";
        # Draw the login screen at 2x for the Retina screen (the default, "auto",
        # left it tiny)
        services.xserver.displayManager.lightdm.greeters.slick.extraConfig = ''
          enable-hidpi=on
        '';

        # The kids' apps, on top of the Mint ones Cinnamon brings
        environment.systemPackages = with pkgs; [
          libreoffice
          gimp
          git # nix needs it for flakes
          vim
        ];

        # My account has to exist here too, or booting kids mode would delete
        # his password (see accounts.nix). Also used for sudo and SSH.
        users.users.${username} = {
          isNormalUser = true;
          description = "Jeff Winget";
          extraGroups = [
            "networkmanager"
            "wheel"
          ];
        };
      };
  };
}
