{
  lib,
  stdenvNoCC,
  fetchFromTangled,
  nodejs,
  pnpm_11,
  pnpmCacheConfigHook,
  fetchPnpmCache,
}:
let
  pnpm = pnpm_11;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tranquil-frontend";
  version = "0.10.0";

  src = fetchFromTangled {
    did = "did:plc:jj6ajj6duxnlthwtnob4qyuv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-awh86cu/Ujvi6iQOswgen4H3AeY37KZjvkgXz7nj1P0=";
  };
  sourceRoot = "${finalAttrs.src.name}/frontend";

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;

    hash = "sha256-4+ftLb/cWFYkb+dZghfXOXhjeosMFkC559ktQwOMx60=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pnpm
    nodejs
    pnpmCacheConfigHook
  ];

  buildPhase = ''
    runHook preBuild
    pnpm build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    cp -r ./dist $out
    runHook postInstall
  '';

  meta = {
    description = "First party frontend for the Tranquil PDS implementation";
    homepage = "https://tangled.org/tranquil.farm/tranquil-pds";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      nelind
      pyrox0
    ];
  };
})
