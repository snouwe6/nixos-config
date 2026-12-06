# Bootloader and CachyOS kernel with the Intel Xe driver.
{ cachyos-kernel, ... }:

{
  boot.loader.limine.enable = true;
  # HP drops USB boot entries: install Limine at the removable fallback path EFI/BOOT/BOOTX64.EFI instead.
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.limine.efiInstallAsRemovable = true;

  boot.kernelPackages = cachyos-kernel.legacyPackages.x86_64-linux.linuxPackages-cachyos-latest;
  boot.kernelModules = [ "kvm-intel" ];
  # Iris Xe (8086:46a8) defaults to i915: hand it to xe. Fallback: an older Limine entry.
  boot.kernelParams = [
    "nowatchdog"
    "i915.force_probe=!46a8"
    "xe.force_probe=46a8"
  ];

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
