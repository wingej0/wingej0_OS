{ config, pkgs, ... }:
let
  # TEMP: newer Go refuses to link libtantivy_go.a because it carries LTO
  # bitcode ("disallowed LTO section .llvmbc in #cgo LDFLAGS"). Strip the
  # bitcode sections from the archive copy before the Go build. Remove once
  # nixpkgs' anytype-heart builds on its own.
  anytype = pkgs.anytype.override {
    anytype-heart = pkgs.anytype-heart.overrideAttrs (old: {
      preBuild = old.preBuild + ''
        for a in deps/libs/*/libtantivy_go.a; do
          chmod u+w "$a"
          ${pkgs.binutils-unwrapped}/bin/objcopy \
            --remove-section=.llvmbc --remove-section=.llvmcmd "$a"
        done
      '';
    });
  };
in
{
  environment.systemPackages = with pkgs; [
    onlyoffice-desktopeditors
    libreoffice
    evince
    anytype
    (callPackage ../pkgs/bibisco.nix { })
    apostrophe
    pdfarranger
  ];
}
