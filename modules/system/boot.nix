# Bootloader and CachyOS kernel with the Intel Xe driver.
{ cachyos-kernel, ... }:

{
  boot.loader.limine.enable = true;
  # HP drops USB boot entries: install Limine at the removable fallback path EFI/BOOT/BOOTX64.EFI instead.
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.limine.efiInstallAsRemovable = true;

  boot.kernelPackages =
    cachyos-kernel.legacyPackages.x86_64-linux.linuxPackages-cachyos-latest;
  boot.kernelModules = [ "xe" "kvm-intel" ];
  boot.kernelParams = [ "quiet" "nowatchdog" ];

  # Aggressive RAM / responsiveness tuning.
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.vfs_cache_pressure" = 50;
    "vm.dirty_ratio" = 10;
    "vm.dirty_background_ratio" = 5;
    "vm.page-cluster" = 0;
    "vm.compaction_proactiveness" = 20;
  };
}
