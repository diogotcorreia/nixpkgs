{
  lib,
  stdenv,
  fetchFromGitHub,
  pnpm_10,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  nodejs,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "meshtastic-web";
  version = "2.6.7";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "meshtastic";
    repo = "web";
    tag = "v${finalAttrs.version}";
    hash = "sha256-71/Wr/b42fknVCdeO99AI4ZpJk8Smkse/TFisKLzBCQ=";
    fetchSubmodules = true;
    leaveDotGit = true;
    postFetch = ''
      cd "$out"
      git rev-parse --short HEAD > $out/COMMIT
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };

  pnpmWorkspaces = [ "*" ];
  pnpmRoot = "packages/web";
  mitmCache = fetchPnpmCache {

    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    hash = "sha256-93gMd5/eClP/IWKwR4nRi1taXTyl2gII7c9faG/y9d0=";
  };

  nativeBuildInputs = [
    pnpm_10
    pnpmCacheConfigHook
    nodejs
  ];

  preConfigure = ''
    substituteInPlace packages/web/vite.config.ts \
      --replace-fail "hash = \"DEV\"" "hash = \"$(cat COMMIT)\"" \
      --replace-fail "version = \"v0.0.0\"" "version = \"${finalAttrs.version}\""
  '';

  buildPhase = ''
    runHook preBuild

    pushd packages/web
    pnpm install
    pnpm run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -ar dist/. $out/

    runHook postInstall
  '';

  meta = {
    description = "Meshtastic Web Client/JS Monorepo";
    homepage = "https://github.com/meshtastic/web";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
    maintainers = [ ];
  };
})
