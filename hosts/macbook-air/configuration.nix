# 2020 MacBook Air (Intel i3, Apple T2), dual-booting with macOS.
{ hostname, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = hostname;

  boot.loader.efi.canTouchEfiVariables = false;

  # GRUB instead of systemd-boot, which can't enlarge its text on the Retina
  # screen. Older generations go in a submenu. Looks: boot-menu.nix.
  boot.loader.systemd-boot.enable = false;
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true; # EFI/BOOT/BOOTX64.EFI, where the Mac looks
    configurationLimit = 5;
  };

  # Wi-Fi (BCM4377, "fiji"): with offloading on, the chip stops answering as soon
  # as NetworkManager scans ("Timeout on response for query command").
  # Disabling offload features fixes it.
  boot.extraModprobeConfig = ''
    options brcmfmac feature_disable=0x82000
  '';

  # Suspend: the Wi-Fi chip refuses to suspend ("Failed to put system to sleep ...
  # Input/output error"), so unload its driver before sleeping and reload it after.
  # (Leave the t2bce modules alone: t2linux says unloading them breaks resume.)
  powerManagement.powerDownCommands = ''
    ${pkgs.kmod}/bin/modprobe -r brcmfmac_wcc || true
    ${pkgs.kmod}/bin/modprobe -r brcmfmac || true
  '';
  powerManagement.resumeCommands = ''
    ${pkgs.kmod}/bin/modprobe brcmfmac
  '';

  # The T2 chip shows up as a USB Ethernet card (MAC ac:de:48:00:11:22).
  # NetworkManager keeps trying to connect it ("Activation of network connection
  # failed" notifications), so tell it to ignore that interface.
  networking.networkmanager.unmanaged = [ "mac:ac:de:48:00:11:22" ];

  # Lets the Darter Pro deploy here:
  #   nixos-rebuild switch --flake .#macbook-air --target-host wingej0@macbook-air.local --sudo --ask-sudo-password
  services.openssh.enable = true;
  # Accept store paths copied in by wingej0 (unsigned builds from the Darter Pro).
  nix.settings.trusted-users = [ "root" "wingej0" ];

  # Set to the value nixos-generate-config writes on install day.
  system.stateVersion = "26.11";
}
