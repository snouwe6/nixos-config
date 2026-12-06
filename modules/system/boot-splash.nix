# Neat boot: Catppuccin Mocha Plymouth splash + styled Limine menu.
{ pkgs, ... }:

{
  boot.plymouth = {
    enable = true;
    theme = "catppuccin-mocha";
    themePackages = [ (pkgs.catppuccin-plymouth.override { variant = "mocha"; }) ];
    logo = "${pkgs.nixos-icons}/share/icons/hicolor/48x48/apps/nix-snowflake-white.png";
    showDelay = 0;
  };

  boot.loader.timeout = 5;
  boot.loader.limine = {
    enableEditor = false; # prevents init=/bin.sh root bypass
    maxGenerations = 10; # keep the 512M ESP tidy
    style = {
      wallpaperStyle = "stretched";
      interface = {
        branding = "black-snow";
        brandingColor = "CBA6F7";
        helpColor = "A6E3A1";
        helpColorBright = "F9E2AF";
      };
    };
  };
}
