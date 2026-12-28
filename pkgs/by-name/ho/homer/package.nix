{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  pnpm_10,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  nodejs,
  dart-sass,
  nix-update-script,
  nixosTests,
}:

stdenvNoCC.mkDerivation rec {
  pname = "homer";
  version = "26.12.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "bastienwirtz";
    repo = "homer";
    rev = "v${version}";
    hash = "sha256-lbiZEpodsRvTVK+vlg9QGx1w+gxIRZZe4/3MZEm8MLI=";
  };

  mitmCache = fetchPnpmCache {
    inherit
      pname
      version
      src
      ;

    hash = "sha256-VTI9tiugx7aGBIMxAq/O9VuIyB1VHGsJ80BY6yQYMg0=";
  };

  nativeBuildInputs = [
    nodejs
    dart-sass
    pnpmCacheConfigHook
    pnpm_10
  ];

  buildPhase = ''
    runHook preBuild

    # force the sass npm dependency to use our own sass binary instead of the bundled one
    substituteInPlace node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'
    pnpm build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -R dist/* $out/

    # Remove sample/demo files from output
    rm -f $out/assets/*.yml.dist
    rm -f $out/assets/*.css.sample

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (nixosTests.homer) caddy nginx;
    };
  };

  meta = {
    description = "Very simple static homepage for your server";
    homepage = "https://github.com/bastienwirtz/homer";
    changelog = "https://github.com/bastienwirtz/homer/releases";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      stunkymonkey
      christoph-heiss
    ];
    platforms = lib.platforms.all;
  };
}
