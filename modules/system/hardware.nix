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

  powerManagement.enable = true; # intel_pstate + power-profiles-daemon pick the CPU policy
  # Bluetooth, battery and power profiles: the shells (iNiR, Noctalia) read these.
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  # Housekeeping / disk hygiene.
  boot.tmp.cleanOnBoot = true;

  environment.variables = {
    LIBVA_DRIVER_NAME = "iHD"; # GPU video decode (wallpapers, browser) via intel-media-driver
  };

}
