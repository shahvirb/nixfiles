{ pkgs, inputs, ... }:
let
  pkgs-unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config = {
      allowUnfree = true;
      allowUnfreePredicate = (_: true);
    };
  };

  # nixpkgs' rtk lags far behind (0.41.0 lacks `rtk hook opencode`, which the
  # synced opencode-config plugins/rtk.ts needs), so use the upstream static
  # musl release binary. Bump version + hash from the release's checksums.txt.
  rtk = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "rtk";
    version = "1.4.0";
    src = pkgs.fetchurl {
      url = "https://github.com/rtk-ai/rtk/releases/download/v${version}/rtk-x86_64-unknown-linux-musl.tar.gz";
      hash = "sha256-3oS9NCZtC894t6M8lOYDYRrSnfPqz4zCTOxBFGbRQck=";
    };
    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 rtk $out/bin/rtk
      runHook postInstall
    '';
    meta = {
      description = "CLI proxy that reduces LLM token consumption";
      homepage = "https://github.com/rtk-ai/rtk";
      platforms = [ "x86_64-linux" ];
      mainProgram = "rtk";
    };
  };
in
{
  home.packages = [
    pkgs-unstable.opencode
    pkgs.nodejs
    rtk
  ];
}
