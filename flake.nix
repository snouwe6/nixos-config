{
  description = "black-snow: NixOS on an HP Elite x360 (Hyprland, Niri + iNiR, Umbriel + Noctalia)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Deliberately NOT following our nixpkgs: the kernel's binary cache is built against its own
    # pinned nixpkgs, and following ours would make the kernel compile locally.
    cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ytm-rs = {
      url = "github:grapedjuice/ytm-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    inir = {
      url = "github:snowarch/inir";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      cachyos-kernel,
      zen-browser,
      home-manager,
      luciole,
      inir,
      ytm-rs,
      ...
    }:
    {
      nixosConfigurations.black-snow = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit
            cachyos-kernel
            zen-browser
            ytm-rs
            ;
        };
        modules = [
          ./hosts/black-snow
          home-manager.nixosModules.home-manager
          luciole.nixosModules.default
          inir.nixosModules.default
        ];
      };
    };
}
