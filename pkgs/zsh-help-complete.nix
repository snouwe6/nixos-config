# zsh-help-complete: option completion from man pages, fish files and tldr for commands that
# ship no completion of their own. Not in nixpkgs, so it is pinned here to a release tag.
# Default mode only reads man pages; it never runs a program with --help unless
# `zstyle ':zhc:*' man yes` is set (it is not).
{ stdenvNoCC, fetchFromGitHub }:

stdenvNoCC.mkDerivation {
  pname = "zsh-help-complete";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "tanaydin";
    repo = "zsh-help-complete";
    rev = "v0.13.0";
    hash = "sha256-DF+5MYB4zAxZXj/b/ZyqDrjYBnRoDTxfrJUSWbPh+f4=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    install -Dm444 zsh-help-complete.plugin.zsh $out/share/zsh-help-complete/zsh-help-complete.plugin.zsh
    install -Dm444 LICENSE $out/share/licenses/zsh-help-complete/LICENSE
  '';

  meta = {
    description = "Tab completion for options of commands without completions, from man pages";
    homepage = "https://github.com/tanaydin/zsh-help-complete";
    license = "MIT";
  };
}
