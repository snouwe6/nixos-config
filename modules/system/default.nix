# System basics: boot, nix, hardware, users, shell, housekeeping.
{
  imports = [
    ./boot.nix
    ./boot-splash.nix
    ./hardware.nix
    ./locale.nix
    ./maintenance.nix
    ./nix.nix
    ./rebuild.nix
    ./shell.nix
    ./users.nix
    ./zsh.nix
  ];
}
