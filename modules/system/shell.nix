# zsh, starship prompt, and the amen-* alias family.
{ pkgs, ... }:

{
  programs.zsh.enable = true;
  environment.localBinInPath = true; # ~/.local/bin (homecoming, own scripts) on PATH
  # The NixOS starship module wires itself into zsh automatically.
  programs.starship.enable = true;
  users.users.root.shell = pkgs.zsh;

  environment.shellAliases = {
    # Rebuild / system actions (piped through nix-output-monitor).
    "amen-rebuild" = "sudo -v && sudo nixos-rebuild switch --flake /etc/nixos#black-snow |& nom";
    "amen-test" = "sudo -v && sudo nixos-rebuild test --flake /etc/nixos#black-snow |& nom";
    "amen-boot" = "sudo -v && sudo nixos-rebuild boot --flake /etc/nixos#black-snow |& nom";
    "amen-build" = "nom build /etc/nixos#nixosConfigurations.black-snow.config.system.build.toplevel";
    "amen-upgrade" = "sudo -v && sudo nixos-rebuild switch --upgrade --flake /etc/nixos#black-snow |& nom";
    "amen-flake-update" = "cd /etc/nixos && nix flake update && sudo -v && sudo nixos-rebuild switch --flake /etc/nixos#black-snow |& nom";
    "amen-rollback" = "sudo -v && sudo nixos-rebuild switch --rollback";
    "amen-generations" = "nixos-rebuild list-generations";
    "amen-gc" = "sudo nix-collect-garbage -d";
    "amen-clean" = "sudo nix-collect-garbage -d && sudo nix-store --optimise";
    "amen-version" = "nixos-version";
    "amen-store" = "nix path-info -r /run/current-system";
    "amen-launch" = "vicinae";

    # Config navigation / editing.
    "amen-conf" = "cd /etc/nixos";
    "amen-edit" = "nvim /etc/nixos/hosts/black-snow/default.nix";
    "amen-edit-boot" = "nvim /etc/nixos/modules/system/boot.nix";
    "amen-edit-locale" = "nvim /etc/nixos/modules/system/locale.nix";
    "amen-edit-nix" = "nvim /etc/nixos/modules/system/nix.nix";
    "amen-edit-hardware" = "nvim /etc/nixos/modules/system/hardware.nix";
    "amen-edit-desktops" = "nvim /etc/nixos/modules/desktop/compositors.nix";
    "amen-edit-shell" = "nvim /etc/nixos/modules/system/shell.nix";
    "amen-edit-users" = "nvim /etc/nixos/modules/system/users.nix";
    "amen-edit-packages" = "nvim /etc/nixos/modules/packages.nix";
    "amen-list" = "tree -a -I .git /etc/nixos";

    # Agent CLI shortcuts.
    "kilo" = "kilocode";
    "zen-browser" = "zen-beta";
  };
}
