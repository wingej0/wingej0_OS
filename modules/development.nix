{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    zed-editor-fhs
    vscode-fhs
    insomnia
    (pkgs.dbeaver-bin.override { openjdk21 = pkgs.jdk25; })
  ];
}
