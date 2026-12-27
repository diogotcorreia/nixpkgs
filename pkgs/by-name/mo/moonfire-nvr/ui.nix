{
  stdenv,
  moonfire-nvr,
  nodejs,
  pnpmCacheConfigHook,
  pnpm_10,
  fetchPnpmCache,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "moonfire-nvr-ui";
  inherit (moonfire-nvr) version src;

  sourceRoot = "${finalAttrs.src.name}/ui";

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm_10
  ];

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    sourceRoot = "${finalAttrs.src.name}/ui";

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  buildPhase = ''
    runHook preBuild

    pnpm run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -r dist $out

    runHook postInstall
  '';

  meta = moonfire-nvr.meta // {
    description = "Moonfire UI";
  };
})
