{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  pnpm_11,
  nix-update-script,
}:

let
  pnpm = pnpm_11;
in
buildNpmPackage (finalAttrs: {
  pname = "nezha-theme-user";
  version = "2.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hamster1963";
    repo = "nezha-dash-v2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ECunE/tW83Ndp953SPiuZ5o8CozcI1GccgF8bhS1xtY=";
  };

  postPatch = ''
    # We cannot directly get the git commit hash from the tarball
    substituteInPlace vite.config.ts \
      --replace-fail 'git rev-parse --short HEAD' 'echo ${finalAttrs.src.rev}'
    substituteInPlace src/components/Footer.tsx \
      --replace-fail '/commit/' '/tree/'
  '';

  nativeBuildInputs = [ pnpm ];

  npmDeps = null;
  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    hash = "sha256-rM4YZwP1bn093lS8i3uhmDLD6GNowYGinEk901iVVuc=";
  };
  npmConfigHook = pnpmCacheConfigHook;

  dontNpmInstall = true;
  installPhase = ''
    runHook preInstall

    cp -r dist $out

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Nezha monitoring user frontend based on next.js";
    changelog = "https://github.com/hamster1963/nezha-dash-v2/releases/tag/v${finalAttrs.version}";
    homepage = "https://github.com/hamster1963/nezha-dash-v2";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ moraxyc ];
  };
})
