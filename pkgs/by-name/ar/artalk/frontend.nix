{
  lib,
  stdenvNoCC,
  nodejs,
  pnpmCacheConfigHook,
  pnpm_10,
  fetchPnpmCache,

  artalk,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "${artalk.pname}-frontend";

  inherit (artalk) src version;

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm_10
  ];

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  # vite-plugin-checker spawns a chokidar watcher during the build, which on
  # Darwin exhausts the file descriptor limit with native fs.watch.
  env.CHOKIDAR_USEPOLLING = lib.optionalString stdenvNoCC.hostPlatform.isDarwin "true";

  buildPhase = ''
    runHook preBuild

    pnpm build:all
    pnpm build:plugin-kit
    pnpm build:auth

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{dist/{i18n,plugins},sidebar}

    # dist
    cp ./ui/artalk/dist/{Artalk,ArtalkLite}.{css,iife.js,js} $out/dist
    cp ./ui/artalk/dist/i18n/*.js $out/dist/i18n
    cp ./ui/plugin-*/dist/*.js $out/dist/plugins

    # sidebar
    cp -r ./ui/artalk-sidebar/dist/* $out/sidebar

    runHook postInstall
  '';
})
