# iNiR shell (official flake module): shell, user service, groups, portals, Qt theming.
# Niri, sddm and the rest come from compositors.nix, so iNiR's own desktop bundle stays off.
{ ... }:

{
  programs.inir = {
    enable = true;
    users = [ "snouwe" ];
    desktop.enable = false;
  };

  # iNiR belongs to niri only. Without this, a crash on niri exit triggers
  # Restart=on-failure and it comes back inside Hyprland/Umbriel.
  systemd.user.services.inir.unitConfig.ConditionEnvironment = "XDG_CURRENT_DESKTOP=niri";
}
