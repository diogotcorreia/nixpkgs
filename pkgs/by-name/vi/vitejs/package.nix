{
  lib,
  stdenv,
  fetchFromGitHub,
  pnpm_12,
  nodejs_24,
  makeWrapper,
  pnpmCacheConfigHook,
  fetchPnpmCache,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vitejs";
  version = "8.4.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vitejs";
    repo = "vite";
    rev = "v${finalAttrs.version}";
    hash = "sha256-y0BByEueKLOTxqlSB390ro7tXJNpoWGQKS+br6VEY9w=";
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs_24
    pnpmCacheConfigHook
    pnpm_12
  ];

  pnpmWorkspaces = [ "vite" ];
  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  buildPhase = ''
    runHook preBuild

    pnpm --filter=vite build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,lib/vite}
    cp -r {packages,node_modules} $out/lib/vite

    makeWrapper ${lib.getExe nodejs_24} $out/bin/vite \
      --inherit-argv0 \
      --add-flags $out/lib/vite/packages/vite/bin/vite.js

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v(\\d+\\.\\d+\\.\\d+)$"
    ];
  };

  meta = {
    description = "Frontend tooling for NodeJS";
    homepage = "https://github.com/vitejs/vite";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "vite";
  };
})
