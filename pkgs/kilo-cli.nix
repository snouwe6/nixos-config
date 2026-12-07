# Kilo CLI from the upstream release binary. nixpkgs marks its own build as
# broken (nixpkgs#542516), and the bun-compiled binary breaks if patched, so it
# runs unmodified inside an FHS environment instead.
{
  stdenvNoCC,
  fetchurl,
  buildFHSEnv,
}:

let
  version = "7.8.40";

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "kilo-cli-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://github.com/Kilo-Org/kilocode/releases/download/v${version}/kilo-linux-x64.tar.gz";
      hash = "sha256-XM3Yly8bVzBsKOYToYELh6lSJNlms4GJehK9rk2b8NE=";
    };

    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    dontFixup = true; # keep the embedded payload intact

    installPhase = ''
      mkdir -p $out/libexec
      cp -r . $out/libexec/kilo
    '';
  };
in
buildFHSEnv {
  pname = "kilo";
  inherit version;
  # /etc/nixos is not part of the FHS view; bind it so kilo can run in the config repo.
  extraBwrapArgs = [ "--bind-try /etc/nixos /etc/nixos" ];
  runScript = "${unwrapped}/libexec/kilo/kilo";
  meta = {
    description = "Kilo Code CLI (upstream release binary)";
    homepage = "https://github.com/Kilo-Org/kilocode";
    mainProgram = "kilo";
    platforms = [ "x86_64-linux" ];
  };
}
