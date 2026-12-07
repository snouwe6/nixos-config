# Nix settings: flakes, an explicit unfree allow-list, binary caches (incl. CachyOS kernel).
{ lib, ... }:

{
  # Only these unfree packages may be installed; anything new fails evaluation instead of slipping in.
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "claude-code"
      "linux-firmware" # redistributable firmware blobs (wifi, GPU, sound)
    ];
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://hyprland.cachix.org"
      "https://cache.lantian.pub/lantian"
      "https://poop.cachix.org" # built by this repo's GitHub Actions
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "poop.cachix.org-1:murpSr03Ng3hQKOtkxsIxr2vpQML7EbKusBG2XZbIFA="
    ];
    auto-optimise-store = true;
    # Big downloads: a larger buffer avoids "download buffer is full" stalls; more parallel fetches.
    # Both are limits, not allocations: memory is only used while a download needs it.
    download-buffer-size = 524288000; # 500 MiB
    http-connections = 64;
  };
}
