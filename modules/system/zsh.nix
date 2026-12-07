# zsh completion for every interactive shell: sane styles, suggestions from history,
# completions for tools that ship none (kilo, lazygit) and option completion from man pages.
{ pkgs, ... }:

let
  zhc = pkgs.callPackage ../../pkgs/zsh-help-complete.nix { };

  # kilo and lazygit ship no completion files, but both can print one.
  # kilo's is a generic yargs script (it asks `kilo --get-yargs-completions` at Tab time),
  # so a committed copy never goes stale; lazygit's is generated from the exact package.
  extraCompletions = pkgs.runCommand "amen-zsh-completions" { } ''
    install -Dm444 ${../../configs/zsh/_kilo} $out/share/zsh/site-functions/_kilo
    mkdir -p $out/share/zsh/site-functions
    ${pkgs.lazygit}/bin/lazygit completion zsh > $out/share/zsh/site-functions/_lazygit
  '';
in
{
  programs.zsh = {
    histSize = 50000; # the suggestions below are drawn from history
    autosuggestions.enable = true; # grey inline suggestion, right arrow accepts
    syntaxHighlighting.enable = true;

    # /etc/zshrc runs compinit before this block, so styles and plugins can rely on it.
    interactiveShellInit = ''
      # Menu you can walk with the arrow keys; Shift+Tab goes back.
      zstyle ':completion:*' menu select
      bindkey '^[[Z' reverse-menu-complete
      setopt AUTO_MENU COMPLETE_IN_WORD ALWAYS_TO_END LIST_PACKED

      # Case-insensitive, then partial words after . _ -  (fb matches foo-bar).
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'

      # Colors from LS_COLORS, grouped results with headings, a clear "nothing" message.
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
      zstyle ':completion:*' group-name '''
      zstyle ':completion:*:descriptions' format '%F{magenta}-- %d --%f'
      zstyle ':completion:*:warnings' format '%F{red}no matches%f'
      zstyle ':completion:*' special-dirs true
      zstyle ':completion:*' squeeze-slashes true

      # Cache slow completers (nix, git, package names).
      zstyle ':completion:*' use-cache yes
      zstyle ':completion:*' cache-path "''${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

      # Option completion from man pages for commands without a completion. Only for
      # the normal user, never root. Default mode reads man pages and runs nothing.
      if [[ $EUID -ne 0 && $USER == snouwe ]]; then
        source ${zhc}/share/zsh-help-complete/zsh-help-complete.plugin.zsh
      fi
    '';
  };

  environment.systemPackages = [
    extraCompletions
    pkgs.nix-zsh-completions
    pkgs.zsh-completions
  ];
}
