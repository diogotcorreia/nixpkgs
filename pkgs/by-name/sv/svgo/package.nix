{
  fetchFromGitHub,
  lib,
  makeWrapper,
  nodejs,
  stdenv,
  pnpm_11,
  fetchPnpmCache,
  pnpmBuildHook,
  pnpmCacheConfigHook,
}:

let
  pnpm = pnpm_11;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "svgo";
  version = "4.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "svg";
    repo = "svgo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fwSuYPv9y16r6fCmxzqynTaq4FdrplNRrNH30tagJgI=";
  };

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname src version;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmCacheConfigHook
    pnpmBuildHook
    makeWrapper
  ];

  preInstall = ''
    CI=true pnpm prune --prod --ignore-scripts
    # Clean up broken symlinks left behind by `pnpm prune`
    # https://github.com/pnpm/pnpm/issues/3645
    find node_modules -xtype l -delete
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/lib/svgo"
    cp -r bin lib node_modules package.json plugins "$out/lib/svgo"
    makeWrapper '${lib.getExe nodejs}' "$out/bin/svgo" \
      --add-flags "$out/lib/svgo/bin/svgo.js"

    runHook postInstall
  '';

  meta = {
    changelog = "https://github.com/svg/svgo/releases/tag/${finalAttrs.src.tag}";
    description = "Node.js tool for optimizing SVG files";
    homepage = "https://github.com/svg/svgo";
    license = lib.licenses.mit;
    mainProgram = "svgo";
    maintainers = [ ];
    platforms = lib.platforms.all;
  };
})
