{
  lib,
  fetchFromGitHub,
  fetchPnpmCache,
  nix-update-script,
  nodejs,
  pnpm_10,
  pnpmCacheConfigHook,
  pkg-config,
  rustPlatform,
  sqlite,
  stdenv,
  versionCheckHook,
}:

let
  pnpm = pnpm_10;
in
rustPlatform.buildRustPackage (
  finalAttrs:
  let
    webui = stdenv.mkDerivation {
      pname = "${finalAttrs.pname}-webui";
      inherit (finalAttrs) version src;

      sourceRoot = "${finalAttrs.src.name}/ui";
      mitmCache = finalAttrs.pnpmDeps;

      nativeBuildInputs = [
        nodejs
        pnpm
        pnpmCacheConfigHook
      ];

      buildPhase = ''
        runHook preBuild

        pnpm build

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p $out
        cp -r dist/. $out/

        runHook postInstall
      '';
    };
  in
  {
    pname = "pitchfork";
    version = "2.35.0";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "jdx";
      repo = "pitchfork";
      tag = "v${finalAttrs.version}";
      hash = "sha256-SH56vOVNY7So5+9D3ua4h59obm7cXtCA3FZ7vZNBXl8=";
    };

    cargoHash = "sha256-7qHMYaCugXLoGhv1a8TO7qjiqgW9R8Y6haRiD0WQIzg=";

    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (finalAttrs) pname src version;
      hash = finalAttrs.cargoHash;
    };

    mitmCache = fetchPnpmCache {
      inherit (finalAttrs) pname version src;

      sourceRoot = "${finalAttrs.src.name}/ui";

      hash = "sha256-vYFqIRczOFXKaiUpbvxOeaHCMwhDMRmHqYWw9Qb9+yE=";
    };

    nativeBuildInputs = [ pkg-config ];
    buildInputs = [ sqlite ];

    preBuild = ''
      mkdir -p ui/dist
      cp -r ${webui}/. ui/dist/
    '';

    doCheck = false;

    doInstallCheck = true;
    nativeInstallCheckInputs = [ versionCheckHook ];

    passthru.updateScript = nix-update-script { };

    meta = {
      homepage = "https://pitchfork.jdx.dev";
      description = "Daemons with DX";
      changelog = "https://github.com/jdx/pitchfork/blob/${finalAttrs.src.tag}/CHANGELOG.md";
      license = lib.licenses.mit;
      mainProgram = "pitchfork";
      maintainers = with lib.maintainers; [
        esteve
        anish
      ];
    };
  }
)
