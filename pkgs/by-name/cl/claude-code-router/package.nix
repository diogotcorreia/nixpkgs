{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
  makeBinaryWrapper,
  nodejs,
  pnpm_10,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  versionCheckHook,
}:
let
  pnpm = pnpm_10;
in
buildNpmPackage (finalAttrs: {
  pname = "claude-code-router";
  version = "2.0.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "musistudio";
    repo = "claude-code-router";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Pw+MkOr/yN3Oq88YtpHqYHNQx3AZD/UcJZ1xdcX3DZ8=";
  };

  postPatch = ''
    substituteInPlace packages/cli/src/{cli.ts,utils/index.ts} \
      --replace-fail '"node"' '"${lib.getExe nodejs}"'
  '';

  npmDeps = null;
  mitmCache = fetchPnpmCache {

    inherit (finalAttrs) pname src;

    hash = "sha256-cQvcY7EZOfLHMEvL6wDvVFCF3i9u3op4No8cgFSI4Xw=";
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    pnpm
  ];

  npmConfigHook = pnpmCacheConfigHook;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/claude-code-router
    cp -r dist $out/lib/claude-code-router

    mkdir -p $out/bin
    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/ccr \
      --add-flags "$out/lib/claude-code-router/dist/cli.js"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-v";

  meta = {
    description = "Tool to route Claude Code requests to different models and customize any request";
    homepage = "https://github.com/musistudio/claude-code-router";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      prince213
    ];
    mainProgram = "ccr";
  };
})
