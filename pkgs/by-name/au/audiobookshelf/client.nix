{
  fetchFromGitHub,
  routerBasePath,
  nodejs,

  stdenv,
  fetchPnpmCache,
  pnpm,
  pnpmCacheConfigHook,
  pnpmBuildHook,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "audiobookshelf-client";
  version = "1.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "audiobookshelf";
    repo = "audiobookshelf-client-react";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LZHoo6Q93e2K+6heXYyYbwPG3Iaii+z/kJaj1gjNFt0=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpmBuildHook
    pnpm
  ];

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  env = {
    NEXT_TELEMETRY_DISABLED = "1";
    ROUTER_BASE_PATH = routerBasePath;
  };

  installPhase = ''
    runHook preInstall
    pnpm assemble-runtime
    mv dist/client-react "$out"
    # Apply the base path before the client enters the read-only store.
    cd "$out"
    node -e 'require("./next.config.mjs").default(require("next/constants").PHASE_PRODUCTION_SERVER)'
    rm -r .next/abs-base-path-snapshot
    runHook postInstall
  '';
})
