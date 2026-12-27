{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmCache,
  pnpm_10,
  nodejs,
  pnpmCacheConfigHook,
  nix-update-script,
  testers,
}:
let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "skills";
  version = "1.11.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vercel-labs";
    repo = "skills";
    tag = "v${finalAttrs.version}";
    hash = "sha256-47CkmTmZz4y48XY4RCTQylELMxalOEHh9jiK1UDfI70=";
  };

  mitmCache = fetchPnpmCache {

    inherit (finalAttrs) pname version src;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm
  ];

  buildInputs = [
    nodejs
  ];

  buildPhase = ''
    runHook preBuild

    node_modules/.bin/obuild

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    rm -rf node_modules
    pnpm install --force --offline --production --ignore-scripts

    mkdir -p $out/lib/node_modules/skills/
    mkdir $out/bin
    cp -r dist bin node_modules package.json $out/lib/node_modules/skills

    ln -s $out/lib/node_modules/skills/bin/cli.mjs $out/bin/skills
    chmod +x $out/bin/skills
    patchShebangs $out/bin/skills

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };
  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
  };

  meta = {
    changelog = "https://github.com/vercel-labs/skills/releases/tag/v${finalAttrs.version}";
    description = "The open agent skills tool";
    homepage = "https://github.com/vercel-labs/skills";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "skills";
  };
})
