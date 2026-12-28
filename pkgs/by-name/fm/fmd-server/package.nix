{
  lib,
  buildGoModule,
  fetchFromGitLab,
  fetchPnpmCache,
  nix-update-script,
  nodejs,
  pnpm_11,
  pnpmCacheConfigHook,
  stdenv,
  versionCheckHook,
}:
buildGoModule (
  finalAttrs:
  let
    inherit (finalAttrs.finalPackage.passthru) ui;
  in
  {
    pname = "fmd-server";
    version = "0.17.1";

    __structuredAttrs = true;
    src = fetchFromGitLab {
      owner = "fmd-foss";
      repo = "fmd-server";
      tag = "v${finalAttrs.version}";
      hash = "sha256-3qnb44cSuPI4bB+z/6KPy7zGX4gzcUYmGn9Y2GxFogU=";
    };

    mitmCache = fetchPnpmCache {
      inherit (ui) pname src;

      sourceRoot = "${finalAttrs.src.name}/${ui.pnpmRoot}";

      hash = "sha256-H99WbeOWg8EQ5WM6aPKuDkTbCyNVc9WIRaH7VpfRcJ4=";
    };

    vendorHash = "sha256-VaNSO6J5ZDhzKpc+OSo0IyYczqIoNlz4fUaCqx2Ne/o=";

    preBuild = ''
      cp -r ${ui}/${ui.distRoot} web/
    '';

    nativeInstallCheckInputs = [ versionCheckHook ];
    versionCheckProgramArg = "version";

    doInstallCheck = true;
    passthru.updateScript = nix-update-script { };

    passthru.ui = stdenv.mkDerivation {
      inherit (finalAttrs) version src mitmCache;
      pname = "${finalAttrs.pname}-web-ui";

      pnpmRoot = "web";
      distRoot = "dist";

      nativeBuildInputs = [
        nodejs
        pnpmCacheConfigHook
        pnpm_11
      ];

      buildPhase = ''
        runHook preBuild

        pushd web
        pnpm build
        popd

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p "$out"
        cp -r '${ui.pnpmRoot}/${ui.distRoot}' "$out"

        runHook postInstall
      '';
    };

    meta = {
      description = "Server to communicate with the FindMyDevice app and save the latest (encrypted) location";
      homepage = "https://fmd-foss.org/";
      downloadPage = "https://gitlab.com/fmd-foss/fmd-server";
      license = lib.licenses.gpl3Plus;
      maintainers = with lib.maintainers; [
        j0hax
        jthulhu
        kybe236
      ];
      teams = [ lib.teams.ngi ];
      mainProgram = "fmd-server";
    };
  }
)
