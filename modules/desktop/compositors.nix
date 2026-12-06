# Hyprland (UWSM) + Niri, themed SDDM, docs-backed mac-like keybinds.
{ pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };
  programs.niri.enable = true;
  programs.umbriel.enable = true;
  programs.luciole.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "catppuccin-mocha-mauve";
  };

  # Clean, system-level WM configs (XDG_CONFIG_DIRS = /etc/xdg).
  environment.etc."xdg/hypr/hyprland.conf".source = ../../configs/hypr/hyprland.conf;
  environment.etc."xdg/niri/config.kdl".source = ../../configs/niri/config.kdl;

  environment.systemPackages = [
    (pkgs.catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
    })
    pkgs.xwayland-satellite
    pkgs.hyprlock
    pkgs.hypridle
    pkgs.hyprpaper
    pkgs.hyprsunset
    pkgs.hyprpicker
    pkgs.alacritty
    pkgs.fuzzel
    pkgs.swaylock
    pkgs.swayidle
  ];

  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.swaylock = { };
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
