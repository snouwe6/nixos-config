# black-snow

NixOS flake for an HP Elite x360 830 G9 (Intel Iris Xe), running from an external USB SSD.

| Session | Shell |
|---|---|
| Niri | [iNiR](https://github.com/snowarch/iNiR) |
| Umbriel | [Noctalia](https://github.com/noctalia-dev/noctalia) |
| Hyprland (UWSM) | none yet: bare base for our own dots |

## Layout

```
flake.nix                 inputs and the black-snow system
hosts/black-snow/         this machine: hardware, hostname, stateVersion
modules/system/           boot (Limine, CachyOS kernel, Plymouth), nix, hardware, users, shell, housekeeping
modules/desktop/          compositors, sddm, iNiR
modules/packages.nix      system packages
home/                     Home Manager (per-user dotfiles)
configs/                  fallback Niri config, served from /etc/xdg
home/configs/             live-linked dotfiles: Hyprland (Lua), Niri + iNiR, Umbriel
```

## Notes

- **Boot:** Limine is installed at the removable path `EFI/BOOT/BOOTX64.EFI`, because the firmware drops boot entries for USB disks.
- **Kernel:** `linux-cachyos-latest` from [nix-cachyos-kernel](https://github.com/xddxdd/nix-cachyos-kernel), with the `xe` GPU driver.
- **Not in this repo:** the time zone (set with `timedatectl`) and all passwords.
- **Display:** the LG monitor sits on the left at 75 Hz, and the laptop panel on the right at 4/3 scale.

## Use

```sh
sudo nixos-rebuild switch --flake .#black-snow   # or: amen-rebuild
nix flake update && amen-rebuild                  # update everything
```
