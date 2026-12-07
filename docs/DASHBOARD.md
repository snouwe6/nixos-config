# amen-dash: a fast, pretty TUI for everything Nix (idea draft)

Working name `amen-dash`. One keystroke away from "what state is my system in,
what can I update, what is eating disk, did CI go green". It replaces nothing
at first: the `amen-*` commands stay, and later become thin wrappers around it.

## Why

Today the answers are scattered: `amen-generations`, `nix path-info`, `git log`
on `flake.lock`, the GitHub Actions tab, `journalctl`, `df`. `nom` shows build
progress but nothing else. One screen should show all of it, and be quicker to
open than typing any of those commands.

## Shape: Go front end, Rust core

| Part | Language | Job |
| --- | --- | --- |
| `amen-dash` | Go (Bubble Tea v2, Lip Gloss, Bubbles) | Layout, input, themes, action pane. Same stack as homecoming, so the muscle memory carries over. |
| `amend` | Rust (tokio, serde, notify) | Everything slow or fiddly: reads, watches, parses. No UI. |

They talk over a unix socket (`$XDG_RUNTIME_DIR/amend.sock`) with JSON lines:
Rust pushes snapshots and events, Go sends commands. Two processes keep the UI
smooth: a slow `nix path-info` can never freeze a keypress.

Why Rust for the core: parsing `--log-format internal-json` build streams
without dropping lines, walking `/nix/var/nix/profiles` and the store quickly,
inotify on `/etc/nixos`, reading the journal through libsystemd. Why Go for the
UI: Bubble Tea is the best TUI framework going, and rendering is not the
bottleneck.

Cold start target is under 50 ms: `amend` writes a snapshot to
`~/.cache/amen/snapshot.json` after every change, and the UI paints that first,
then goes live.

## Screens (tabs, `1`-`7` or `tab`)

1. **Overview**: current generation and age, last rebuild result, CI badge
   (build and lint, from the GitHub API), cachix hit rate, free disk, flake.lock
   age, count of pending updates, failed systemd units. All on one screen.
2. **Update**: input-by-input table from `flake.lock` (old rev -> new rev, with
   commit count and date), plus pinned binaries such as kilo (old -> new, from
   `scripts/update-pkgs.sh --check`). `u` updates, `U` updates everything.
3. **Build**: live progress parsed from the nix activity stream: bars per
   derivation, substituted vs built vs downloading, ETA, and the sudo prompt
   handled up front (see risks). A prettier `nom`.
4. **Generations**: size, kernel, date, and `nix store diff-closures` against
   the current one on `enter`. `r` rolls back, `c` previews the clean-up first.
5. **Packages**: fuzzy search of nixpkgs (`nh search` style); `a` adds the pick
   to `modules/packages.nix` in the right group, keeping the list sorted, then
   offers a rebuild.
6. **Health**: statix, deadnix, `nix flake check` results, with jump-to-line
   into nvim; failed units; journal tail with level filters.
7. **Store**: biggest closures, what is pinned by which GC root (including stray
   `result` links), reclaimable space, one-key `amen-clean`.

## Look and feel

- Catppuccin Mocha with Mauve accent to match the rest of the rice, truecolor,
  Nerd Font icons, rounded borders, one-line sparklines for store size and
  build times, braille bars for progress.
- Respects `NO_COLOR` and falls back to plain ASCII on a bare tty (the
  fallback when the desktop is broken matters).
- Keys: `?` help overlay, `/` filter, `enter` details, `esc` back. No mouse
  needed; mouse works anyway.
- Motion: panels slide and fade in short (about 120 ms) transitions, nothing
  appears from nowhere.

## Milestones

1. **Skeleton**: `amend snapshot` prints JSON; Go UI renders Overview from it.
2. **Generations and Store**: list, diff, clean preview, `amen-clean` inside.
3. **Update and Build**: lock diff view and live build progress.
4. **Packages**: search and add-to-config with the sorted-list writer.
5. **CI and cache**: GitHub Actions and cachix status.
6. **Packaging**: `packages.amen-dash` in this flake (`buildGoModule` plus
   `rustPlatform.buildRustPackage`), built and cached by the existing CI, then
   `amen-rebuild`, `amen-update`, `amen-clean` become `amen-dash <cmd>` wrappers.

## Risks and open questions

- **sudo inside a TUI.** `nom` swallowed the password prompt once already. Ask
  for `sudo -v` before the UI takes the screen, or run privileged actions in a
  real PTY pane; never a hidden prompt.
- **Nix output formats** (`internal-json`) are not a stable API. Isolate the
  parser in one Rust module with fixture tests from real builds.
- **Scope creep.** Overview, Generations, Update first. Packages and Health
  only once those feel good.
- **Public repo.** Nothing machine-private in snapshots or fixtures (time zone,
  hotspot passwords, tokens); the GitHub API runs unauthenticated or with the
  `gh` token at run time, never stored.
- **Go in Nix.** `vendorHash` needs bumping on dependency changes; the update
  script can learn that too.
- Name: `amen-dash`, `halo`, `nimbus` are all free.
