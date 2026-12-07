#!/usr/bin/env bash
# Bump hand-packaged upstream binaries in pkgs/ to their newest release.
# Usage: update-pkgs.sh [--check]   (--check only reports, changes nothing)
# Runs on the laptop (amen-update) and in the nightly CI job.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
check_only=false
[ "${1:-}" = "--check" ] && check_only=true

# kilo: github.com/Kilo-Org/kilocode, release asset kilo-linux-x64.tar.gz
update_kilo() {
  local file="$repo/pkgs/kilo-cli.nix" base current tag latest sum sri
  base="https://github.com/Kilo-Org/kilocode/releases"
  current="$(sed -n 's/^  version = "\(.*\)";/\1/p' "$file")"

  # /releases/latest redirects to /releases/tag/vX.Y.Z (no API rate limit).
  tag="$(curl -fsSIL -o /dev/null -w '%{url_effective}' "$base/latest")"
  latest="${tag##*/v}"
  if ! [[ "$latest" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "kilo: could not read the latest version (got '$latest')" >&2
    return 1
  fi
  if [ "$latest" = "$current" ]; then
    echo "kilo: $current is up to date"
    return 0
  fi
  if $check_only; then
    echo "kilo: $current -> $latest available"
    return 0
  fi

  # The hash comes from the release's checksum file, so nothing big is downloaded.
  sum="$(curl -fsSL "$base/download/v$latest/kilo-cli-SHA256SUMS" | awk '$2 ~ /kilo-linux-x64\.tar\.gz$/ { print $1 }')"
  if [ -z "$sum" ]; then
    echo "kilo: v$latest has no kilo-linux-x64.tar.gz checksum, leaving $current" >&2
    return 1
  fi
  sri="$(nix hash convert --hash-algo sha256 --to sri "$sum")"
  sed -i -e "s|^  version = \".*\";|  version = \"$latest\";|" \
    -e "s|hash = \"sha256-[^\"]*\";|hash = \"$sri\";|" "$file"
  echo "kilo: $current -> $latest"
}

update_kilo
