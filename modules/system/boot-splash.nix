# Silent boot: Limine menu, then only the Plymouth splash (hexagon_dots) until the login screen.
{ pkgs, ... }:

{
  boot.plymouth = {
    enable = true;
    theme = "hexagon_dots";
    themePackages = [
      (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ "hexagon_dots" ]; })
    ];
  };

  # No kernel, initrd or systemd text behind the splash.
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "splash"
    "loglevel=3"
    "rd.udev.log_level=3"
    "udev.log_level=3"
    "systemd.show_status=auto"
    "vt.global_cursor_default=0" # no blinking cursor before the splash
  ];

  boot.loader.timeout = 5;
  boot.loader.limine = {
    enableEditor = false; # no editing kernel params at boot (blocks an init=/bin/sh root bypass)
    maxGenerations = 5; # boot menu keeps the 5 newest systems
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
