# AI agents, build tools, launcher, browser, and a tidy terminal toolset.
{
  pkgs,
  zen-browser,
  nixpkgs-stable,
  ytm-rs,
  ...
}:

{
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.systemPackages = with pkgs; [
    # AI agents (latest from nixpkgs-unstable)
    opencode
    claude-code
    nixpkgs-stable.legacyPackages.x86_64-linux.kilocode-cli

    # Launcher / browser / shell
    vicinae
    zen-browser.packages.x86_64-linux.default
    ytm-rs.packages.x86_64-linux.default # YouTube Music client
    noctalia
    scrcpy
    gearlever
    brightnessctl # brightness keys in the WM configs
    libva-utils # vainfo: check GPU video decode
    wl-clipboard # wl-copy / wl-paste
    cliphist # clipboard history
    sound-theme-freedesktop
    ghostty
    zapzap

    # Build visibility
    nix-output-monitor

    # Everyday tools
    git
    gh
    vim
    curl
    wget
    rsync
    zstd
    unzip
    htop
    tree

    # Cool/easy terminal
    neovim
    starship
    fzf
    zoxide
    eza
    bat
    fd
    ripgrep
    jq
    tmux
    lazygit
    yazi
    btop
    fastfetch
  ];
}
