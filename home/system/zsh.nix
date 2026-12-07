{ config, pkgs, ... }:
{
  programs.zsh = {
    enable = true;

    # Completion
    enableCompletion = true;

    # Suggestions and autohighlighting
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # bindkey -e
    defaultKeymap = "emacs";

    history = {
      path = "${config.home.homeDirectory}/.histfile";
      size = 50000;
      save = 50000;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
    };

    shellAliases = {
      ls = "eza --icons=auto";
      ll = "eza -la --icons=auto";
      lt = "eza --tree --icons=auto";
      cat = "bat";
      du = "dust";
      grep = "rg";
      zed = "zeditor";
    };

    initContent = ''
      fastfetch
    '';

  };

  # deploy-air [host]: build the MacBook Air's system here, keep it as a profile
  # (so garbage collection never deletes the T2 kernel, which isn't in any
  # binary cache), then switch the Air to it over SSH.
  home.packages = [
    (pkgs.writeShellScriptBin "deploy-air" ''
      set -euo pipefail
      flake="$HOME/.dotfiles"
      host="''${1:-macbook-air.local}"
      profiles="$HOME/.local/state/nix/profiles"
      mkdir -p "$profiles"
      cd "$flake"
      nix build "$flake#nixosConfigurations.macbook-air.config.system.build.toplevel" \
        --profile "$profiles/macbook-air"
      nixos-rebuild switch --flake "$flake#macbook-air" \
        --target-host "wingej0@$host" --sudo --ask-sudo-password
    '')
  ];

  # Install extra tools
  programs.zoxide.enable = true;
  programs.fzf.enable = true;
}
