# Home Manager, wired into the system build: one `amen-rebuild` updates system and home.
_:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup"; # move existing files aside instead of failing
    users.snouwe = import ./snouwe.nix;
  };
}
