# Apple's Wi-Fi/Bluetooth firmware (brcm), kept in a private repo because the
# blobs are Apple's and this repo is public.
#
# On install day: see install-macbook-air.md, step 4.2.
{ inputs, pkgs, ... }:
{
  hardware.firmware = [
    (pkgs.stdenvNoCC.mkDerivation {
      name = "apple-t2-brcm-firmware";
      src = inputs.t2-firmware;
      installPhase = ''
        mkdir -p $out/lib/firmware/brcm
        cp -r ./* $out/lib/firmware/brcm/
      '';
    })
  ];
}
