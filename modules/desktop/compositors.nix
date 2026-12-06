# Compositors (Hyprland via UWSM, Niri, Umbriel), sddm login, and the tools they share.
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

  # Fallback Niri config for users without their own (snouwe's comes from home/configs/niri).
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
  security.pam.services.hyprlock = { }; # without it hyprlock rejects every password
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Electron/Chromium apps: native Wayland
    YTM_WAYLAND = "1"; # ytm-rs: stay on Wayland even with "Close to tray" on (it would switch to XWayland)
  };
}
