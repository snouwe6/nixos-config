# amen-rebuild / amen-flake-update: switch, and only if the switch worked, commit and push /etc/nixos.
{ pkgs, ... }:

let
  rebuild = pkgs.writeShellScriptBin "amen-rebuild" ''
    set -euo pipefail
    cd /etc/nixos
    sudo -v # ask for the password before nom takes the screen
    git add -A # flakes only see files git knows about
    # nh: build with nom output, show the package diff, then switch; CPU in performance mode while it runs.
    ${pkgs.power-profiles-daemon}/bin/powerprofilesctl launch -p performance -r "amen-rebuild" -- \
      ${pkgs.nh}/bin/nh os switch /etc/nixos -H black-snow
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
    if [ "''${1:-}" = "--now" ]; then
      # Newest of everything right now: not built by CI yet, so slow apps compile here.
      nix flake update
      AMEN_MSG="flake update (local): $(date -I)" exec ${rebuild}/bin/amen-rebuild
    fi
    # Default: take the flake.lock CI already updated, built and cached, so everything downloads.
    git pull -q --rebase --autostash
    echo "amen: flake.lock from CI: $(git log -1 --format='%h %cr' -- flake.lock)"
    exec ${rebuild}/bin/amen-rebuild
  '';
in
{
  programs.nh.enable = true; # also gives plain `nh os switch`, `nh search`
  environment.systemPackages = [
    rebuild
    flakeUpdate
  ];
}
