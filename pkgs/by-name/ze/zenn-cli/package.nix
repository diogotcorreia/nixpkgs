{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  nodejs,
  pnpm_10,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  testers,
  nix-update-script,
}:
let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zenn-cli";
  version = "0.5.4";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "zenn-dev";
    repo = "zenn-editor";
    tag = finalAttrs.version;
    hash = "sha256-U5rKmDi1FSWA/QBeKkVOIJYYeySjDwT9yvEWgPD6YsA=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm_10
    makeWrapper
  ];

  pnpmWorkspaces = [ "zenn-cli..." ];

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;

    hash = "sha256-QwG/8Cd5oTkVq8EhyIaEHnvrpHac5OBulHuipYDcUAs=";
  };

  preBuild = ''
    echo VITE_EMBED_SERVER_ORIGIN="https://embed.zenn.studio" > packages/zenn-cli/.env
  '';

  buildPhase = ''
    runHook preBuild

    pnpm build --no-daemon

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,lib/packages}
    rm -r node_modules packages/zenn-cli/node_modules
    pnpm install --filter=zenn-cli --prod --ignore-scripts
    cp -r node_modules $out/lib
    cp -r packages/zenn-cli $out/lib/packages/zenn-cli

    makeWrapper "${lib.getExe nodejs}" "$out/bin/zenn" \
      --add-flags "$out/lib/packages/zenn-cli/dist/server/zenn.js"

    runHook postInstall
  '';

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Preview Zenn content locally";
    homepage = "https://github.com/zenn-dev/zenn-editor";
    changelog = "https://github.com/zenn-dev/zenn-editor/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ natsukium ];
    mainProgram = "zenn";
    platforms = nodejs.meta.platforms;
  };
})
