# Network, timezone, locale.
{ ... }:

{
  networking.networkmanager.enable = true;
  time.timeZone = null; # set on the machine with timedatectl, kept out of this public repo
  i18n.defaultLocale = "en_US.UTF-8";
}
