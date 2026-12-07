# AI agents, build tools, launcher, browser, and a tidy terminal toolset.
{
  pkgs,
  zen-browser,
  ytm-rs,
  ...
}:

{
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Each group is kept in alphabetical order.
  environment.systemPackages = with pkgs; [
    # AI agents (latest from nixpkgs-unstable)
    claude-code
    (callPackage ../pkgs/kilo-cli.nix { })
    opencode

    # Apps, launcher, desktop helpers
    brightnessctl # brightness keys in the WM configs
    cliphist # clipboard history
    gearlever # AppImage manager
    ghostty
    libva-utils # vainfo: check GPU video decode
    noctalia
    scrcpy
    sound-theme-freedesktop
    vicinae
    wl-clipboard # wl-copy / wl-paste
    ytm-rs.packages.x86_64-linux.default # YouTube Music client
    zapzap
    zen-browser.packages.x86_64-linux.default

    # Build visibility
    nix-output-monitor

    # Nix tooling
    nix-tree # why is X in the closure
    nixd # language server for editing the config

    # Everyday tools
    curl
    gh
    git
    htop
    rsync
    tree
    unzip
    vim
    wget
    zstd

    # Terminal toolset (starship comes from programs.starship)
    bat
    btop
    eza
    fastfetch
    fd
    fzf
    jq
    lazygit
    neovim
    ripgrep
    tmux
    yazi
    zoxide
  ];
}
