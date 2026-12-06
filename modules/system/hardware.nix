# Hardware: Iris Xe, firmware, zram, power, cursor, state version.
{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };
  hardware.firmware = [ pkgs.linux-firmware ];
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 32767;
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = "powersave";
  };
  # Noctalia shell integration (per its NixOS docs).
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  # Housekeeping / disk hygiene.
  boot.tmp.cleanOnBoot = true;

  # Nice, visible cursor.
  environment.systemPackages = [ pkgs.bibata-cursors ];
  environment.variables = {
    LIBVA_DRIVER_NAME = "iHD"; # GPU video decode (wallpapers, browser) via intel-media-driver
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };

}
