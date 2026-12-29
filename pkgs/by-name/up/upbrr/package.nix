{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  versionCheckHook,
  stdenvNoCC,
  nix-update-script,
  nodejs-slim_24,
  pnpm_11,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  pnpmBuildHook,
  ffmpeg-headless,
  makeBinaryWrapper,
}:
let
  pnpm = pnpm_11.override { nodejs-slim = nodejs-slim_24; };
in
buildGo127Module (finalAttrs: {
  pname = "upbrr";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "autobrr";
    repo = "upbrr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1HmR6blnmPH8zMu/dqLSFW3ZFbAtWCL4dLPTYijn2yE=";
  };

  __structuredAttrs = true;

  vendorHash = "sha256-n30ydGJze/gB6+Em7gtGneKxNorRdPnk87ICqg+Hx/o=";

  subPackages = [ "cmd/upbrr" ];

  nativeBuildInputs = [ makeBinaryWrapper ];

  postConfigure = ''
    cp -R ${finalAttrs.passthru.upbrr-webui}/. "internal/webserver/assets"
  '';

  postInstall = ''
    wrapProgram $out/bin/upbrr \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg-headless ]}
  '';

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.src.tag}"
  ];

  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru = {
    upbrr-webui = stdenvNoCC.mkDerivation (finalAttrs': {
      pname = "${finalAttrs.pname}-webui";
      inherit (finalAttrs) src version;

      __structuredAttrs = true;

      nativeBuildInputs = [
        nodejs-slim_24
        pnpmCacheConfigHook
        pnpmBuildHook
        pnpm
      ];

      sourceRoot = "${finalAttrs.src.name}/webui";

      mitmCache = fetchPnpmCache {

        inherit (finalAttrs')
          pname
          src
          sourceRoot
          ;

        hash = "sha256-T8eJkIbpvdtzb0Bwz4IYC8Qy5h8+3VfqFrQmaBte/nQ=";
      };

      pnpmBuildScript = "build:bundle";

      installPhase = ''
        runHook preInstall
        cp -r dist $out
        runHook postInstall
      '';
    });

    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage=upbrr-webui"
      ];
    };
  };

  meta = {
    description = "Guided upload preparation tool for private torrent trackers";
    license = lib.licenses.gpl2Plus;
    homepage = "https://upbrr.com";
    changelog = "https://github.com/autobrr/upbrr/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [
      pta2002
    ];
    mainProgram = "upbrr";
  };
})
