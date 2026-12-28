{
  lib,
  buildNpmPackage,
  pnpm_10,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  fetchFromGitHub,
  nix-update-script,
}:
let
  pnpm = pnpm_10;
in
buildNpmPackage rec {
  pname = "piped";
  version = "0-unstable-2026-09-11";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TeamPiped";
    repo = "piped";
    rev = "70453d1b5795d4acee90a33a2596a315ef72d961";
    hash = "sha256-dDdTUgxJb3/WXCf4os8Q2KzSljBGPXqKq2zOeyuT7pk=";
  };

  nativeBuildInputs = [ pnpm ];
  npmConfigHook = pnpmCacheConfigHook;

  installPhase = ''
    runHook preInstall
    cp dist $out -r
    runHook postInstall
  '';

  npmDeps = null;
  mitmCache = fetchPnpmCache {
    inherit
      pname
      version
      src
      ;
    hash = "sha256-GXyJBIs79TqearQtkyFOjl9/86DPLXlEIqfImhD2Zmg=";
  };

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    homepage = "https://github.com/TeamPiped/Piped";
    description = "Efficient and privacy-friendly YouTube frontend";
    maintainers = [ ];
    license = lib.licenses.agpl3Plus;
  };

}
