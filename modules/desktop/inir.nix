# iNiR shell (official flake module): shell, user service, groups, portals, Qt theming.
# Niri, sddm and the rest come from compositors.nix, so iNiR's own desktop bundle stays off.
{ ... }:

{
  programs.inir = {
    enable = true;
    users = [ "snouwe" ];
    desktop.enable = false;
  };
}
