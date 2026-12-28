{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  fetchPnpmCache,

  # nativeBuildInputs
  pnpm_11,
  pnpmCacheConfigHook,
}:
let
  pnpm = pnpm_11;
in
buildNpmPackage (finalAttrs: {
  pname = "sing-box-dashboard";
  version = "0-unstable-2026-09-03";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "SagerNet";
    repo = "sing-box-dashboard";
    rev = "c4c39ac92c74a76664d43ecc5d3213f6182c7cf2";
    fetchSubmodules = true;
    hash = "sha256-UMyBUBC1v3106Y0ZkIIlo7DdsKhd43BTx5KC47GzK3g=";
  };

  npmDeps = null;
  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    hash = "sha256-AhTcSK8o7OfLvqagISOQDqs++WOf2TFoqo2yNem5j3E=";
  };

  nativeBuildInputs = [ pnpm ];
  npmConfigHook = pnpmCacheConfigHook;

  preBuild = ''
    npm run generate
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r dist/. $out

    runHook postInstall
  '';

  meta = {
    description = "Web dashboard for sing-box";
    homepage = "https://github.com/SagerNet/sing-box-dashboard";
    downloadPage = "https://github.com/SagerNet/sing-box-dashboard";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ prince213 ];
  };
})
