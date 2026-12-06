# Cleanup and housekeeping that run by themselves.
{ ... }:

{
  # Weekly store garbage collection; keep two weeks of rollbacks.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  services.fstrim.enable = true; # weekly TRIM for the SSD
  services.journald.settings.Journal.SystemMaxUse = "300M";
}
