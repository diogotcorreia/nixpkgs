{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmCache,
  pnpm_10,
  pnpmCacheConfigHook,
  nodejs-slim,
  makeBinaryWrapper,
  git,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "dotagents";
  version = "3.5.0";

  src = fetchFromGitHub {
    owner = "getsentry";
    repo = "dotagents";
    tag = finalAttrs.version;
    hash = "sha256-VMminahBR40kLu4LQf0poBg+y5IUotsTe8t/DnyNWtg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  pnpmWorkspaces = [ "@sentry/dotagents..." ];
  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;

    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  nativeBuildInputs = [
    nodejs-slim
    pnpmCacheConfigHook
    pnpm_10
    makeBinaryWrapper
  ];

  buildPhase = ''
    runHook preBuild

    pnpm --filter "@sentry/dotagents..." build

    runHook postBuild
  '';

  preInstall = ''
    rm -rf node_modules packages/*/node_modules
    pnpm install \
      --offline \
      --ignore-scripts \
      --filter="@sentry/dotagents..." \
      --frozen-lockfile \
      --prod
    find packages/*/dist -type f \( -name "*.d.ts" -o -name "*.map" \) -delete
    find node_modules packages/*/node_modules -xtype l -delete
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,lib/dotagents/packages}
    cp -r node_modules $out/lib/dotagents/
    for pkg in dotagents dotagents-lib; do
      mkdir -p $out/lib/dotagents/packages/$pkg
      cp -r packages/$pkg/{package.json,dist,node_modules} $out/lib/dotagents/packages/$pkg/
    done

    makeWrapper ${lib.getExe nodejs-slim} $out/bin/dotagents \
      --prefix PATH : ${lib.makeBinPath [ git ]} \
      --add-flags $out/lib/dotagents/packages/dotagents/dist/cli/index.js

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Package manager for .agents directories";
    homepage = "https://github.com/getsentry/dotagents";
    changelog = "https://github.com/getsentry/dotagents/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ otavio ];
    mainProgram = "dotagents";
    platforms = nodejs-slim.meta.platforms;
  };
})
