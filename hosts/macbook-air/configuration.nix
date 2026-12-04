# 2020 MacBook Air (Intel i3, Apple T2), dual-booting with macOS.
{ hostname, pkgs, ... }:
{
  imports = [
    # Replace with the file nixos-generate-config writes on install day.
    ./hardware-configuration.nix
  ];

  networking.hostName = hostname;

  # Linux has its own 1 GB EFI partition (Apple's ~300 MB one is left alone).
  # Don't write to Mac NVRAM; pick the OS with Option at power-on
  # (Control+click an entry to make it the default).
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.systemd-boot.configurationLimit = 5;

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
  # (full install steps: install-macbook-air.md)
  services.openssh.enable = true;
  # Accept store paths copied in by wingej0 (unsigned builds from the Darter Pro).
  nix.settings.trusted-users = [ "root" "wingej0" ];

  # Set to the value nixos-generate-config writes on install day.
  system.stateVersion = "26.11";
}
