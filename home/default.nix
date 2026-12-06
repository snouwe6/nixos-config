# home-manager: per-user dotfiles (base for rice ports like iNiR). Start empty; add rices under home-manager.users.snouwe.
{ ... }:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup"; # never fail on existing files, move them aside
    users.snouwe = {
      home.stateVersion = "26.05";
    };
  };
}
