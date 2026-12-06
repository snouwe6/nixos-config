# amen-rebuild / amen-flake-update: switch, and only if the switch worked, commit and push /etc/nixos.
{ pkgs, ... }:

let
  rebuild = pkgs.writeShellScriptBin "amen-rebuild" ''
    set -euo pipefail
    cd /etc/nixos
    sudo -v # ask for the password before nom takes the screen
    git add -A # flakes only see files git knows about
    sudo nixos-rebuild switch --flake /etc/nixos#black-snow |& ${pkgs.nix-output-monitor}/bin/nom
    if git diff --cached --quiet; then
      echo "amen: nothing to commit"
    else
      git commit -q -m "''${AMEN_MSG:-rebuild: $(git diff --cached --name-only | tr '\n' ' ')}"
      echo "amen: committed $(git rev-parse --short HEAD)"
    fi
    # CI may have committed a new flake.lock: replay ours on top, then push.
    if git pull -q --rebase && git push -q; then
      echo "amen: pushed"
    else
      echo "amen: switched and committed, but push failed (offline?): run git push later" >&2
    fi
  '';
  flakeUpdate = pkgs.writeShellScriptBin "amen-flake-update" ''
    set -euo pipefail
    cd /etc/nixos
    nix flake update
    AMEN_MSG="flake update: $(date -I)" exec ${rebuild}/bin/amen-rebuild
  '';
in
{
  environment.systemPackages = [ rebuild flakeUpdate ];
}
