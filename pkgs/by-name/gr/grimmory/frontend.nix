{
  src,
  version,

  stdenv,
  nodejs_24,
  pnpm,
  fetchPnpmCache,
  pnpmCacheConfigHook,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "grimmory-frontend";
  inherit version src;

  strictDeps = true;
  __structuredAttrs = true;

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;

    hash = "sha256-LhSWYulsBwFWMBdmDgZmbLL/y/i9x5QQRH6I8N+J82U=";
  };

  nativeBuildInputs = [
    nodejs_24
    pnpm
    pnpmCacheConfigHook
  ];

  pnpmWorkspaces = [ "grimmory" ];

  env.NG_CLI_ANALYTICS = "false";
  # Use JavaScript Sass instead of the bundled Dart executable.
  env.NG_BUILD_SASS_EMBEDDED = "false";
  env.CI = "1";

  buildPhase = ''
    runHook preBuild

    pnpm --filter=grimmory run build:prod

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -rv frontend/dist/grimmory/browser/* $out/

    runHook postInstall
  '';
})
