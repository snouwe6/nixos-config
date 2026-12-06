# Cleanup and housekeeping that run by themselves.
_:

{
  # Weekly: delete old systems but always keep the 5 newest (and anything from the last 3 days).
  programs.nh.clean = {
    enable = true;
    dates = "weekly";
    extraArgs = "--keep 5 --keep-since 3d";
  };
  nix.optimise.automatic = true;

  services.fstrim.enable = true; # weekly TRIM for the SSD
  services.journald.settings.Journal.SystemMaxUse = "300M";
}
