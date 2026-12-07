# amen-rebuild / amen-update / amen-clean: switch (then commit and push /etc/nixos), update, tidy up.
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
  updatePkgs = pkgs.writeShellApplication {
    name = "amen-update-pkgs";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      gawk
      gnused
      nix
    ];
    # The script lives in the repo, so it can change without a rebuild.
    text = ''exec bash /etc/nixos/scripts/update-pkgs.sh "$@"'';
  };
  update = pkgs.writeShellScriptBin "amen-update" ''
    set -euo pipefail
    cd /etc/nixos
    if [ "''${1:-}" = "--now" ]; then
      # Newest of everything right now: not built by CI yet, so slow apps compile here.
      nix flake update
      ${updatePkgs}/bin/amen-update-pkgs
      AMEN_MSG="update (local): $(date -I)" exec ${rebuild}/bin/amen-rebuild
    fi
    # Default: take the flake.lock and package bumps CI already built and cached.
    git pull -q --rebase --autostash
    echo "amen: flake.lock from CI: $(git log -1 --format='%h %cr' -- flake.lock)"
    ${updatePkgs}/bin/amen-update-pkgs # no-op when CI already bumped them
    exec ${rebuild}/bin/amen-rebuild
  '';
  clean = pkgs.writeShellScriptBin "amen-clean" ''
    set -euo pipefail
    if [ "''${1:-}" = "--dry" ]; then
      exec ${pkgs.nh}/bin/nh clean all --keep 5 --keep-since 3d --dry
    fi
    sudo -v
    # Old generations and unreachable store paths (same rule as the weekly timer).
    ${pkgs.nh}/bin/nh clean all --keep 5 --keep-since 3d
    # /etc/nixos/result is a build link that pins an old system in the store.
    rm -f /etc/nixos/result
    sudo journalctl --vacuum-size=300M
    echo "amen: clean. Disk now: $(df -h --output=avail / | tail -1 | tr -d ' ') free"
  '';
in
{
  programs.nh.enable = true; # also gives plain `nh os switch`, `nh search`
  environment.systemPackages = [
    clean
    rebuild
    update
    updatePkgs
  ];
}
