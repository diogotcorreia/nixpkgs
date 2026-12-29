{
  lib,
  stdenv,
  wox,
  fetchPnpmCache,
  nodejs,
  pnpmCacheConfigHook,
  pnpm_11,
  typescript,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "wox-plugin-host-nodejs";
  inherit (wox)
    version
    src
    ;

  sourceRoot = "${finalAttrs.src.name}/wox.plugin.host.nodejs";

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;

    hash = "sha256-To3KXh7Hu5HCp0Q5hPk6RBEuhBr8J6LDzEGpB7IxCHU=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm_11
    typescript
  ];

  preBuild = ''
    # Build the SDK
    pushd ../wox.plugin.nodejs
    chmod -R +w .
    patch -p2 -i ${./plugin-nodejs-fix-rootDir.patch} && tsc
    chmod -R -w .
    popd

    # Replace symlink with a real copy so ncc bundles the SDK
    rm -rf node_modules/@wox-launcher/wox-plugin
    cp -R "../wox.plugin.nodejs" node_modules/@wox-launcher/wox-plugin
  '';

  buildPhase = ''
    runHook preBuild

    pnpm run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 dist/index.js $out/node-host.js

    runHook postInstall
  '';

  meta = {
    inherit (wox.meta)
      description
      homepage
      license
      maintainers
      ;
  };
})
