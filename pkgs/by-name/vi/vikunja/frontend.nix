{
  src,
  version,

  lib,
  stdenv,
  nodejs_24,
  pnpm_12,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  dart-sass,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vikunja-frontend";
  inherit version src;

  __structuredAttrs = true;

  sourceRoot = "${finalAttrs.src.name}/frontend";

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  nativeBuildInputs = [
    nodejs_24
    dart-sass
    pnpmCacheConfigHook
    pnpm_12
  ];

  postPatch = ''
    substituteInPlace src/version.json \
      --replace-fail '"dev"' '"${finalAttrs.version}"'
  '';

  postBuild = ''
    # Force sass-embedded to use our dart-sass instead of bundled binaries.
    substituteInPlace node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'
    pnpm run build
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    pnpm run test:unit --run

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    cp -r dist/ $out

    runHook postInstall
  '';
})
