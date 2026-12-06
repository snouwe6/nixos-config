# black-snow: HP Elite x360 830 G9 (Iris Xe), external USB SSD.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system
    ../../modules/desktop
    ../../modules/packages.nix
    ../../home
  ];

  networking.hostName = "black-snow";
  system.stateVersion = "26.05"; # install release: never bump
}
