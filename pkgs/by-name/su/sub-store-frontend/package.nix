{
  lib,
  buildNpmPackage,
  fetchFromGitHub,

  pnpm_11,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  nix-update-script,
  nodejs,
}:
let
  pnpm = pnpm_11;
in
buildNpmPackage (finalAttrs: {
  pname = "sub-store-frontend";
  version = "2.34.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sub-store-org";
    repo = "Sub-Store-Front-End";
    tag = finalAttrs.version;
    hash = "sha256-RnYM7Rh2m+O0Syk5CECZ14pq1PKkzQpn38EQj0xAdsM=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm
  ];

  npmDeps = null;
  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    hash = "sha256-Kb7SH65J9Tg6rtxKGEsKhnkZrH01muppqnGLyWOOJkA=";
  };

  npmConfigHook = pnpmCacheConfigHook;

  installPhase = ''
    runHook preInstall

    cp -r dist $out

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sub-Store Progressive Web App";
    homepage = "https://github.com/sub-store-org/Sub-Store-Front-End";
    changelog = "https://github.com/sub-store-org/Sub-Store-Front-End/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ moraxyc ];
    platforms = nodejs.meta.platforms;
  };
})
