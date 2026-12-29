{
  stdenv,
  nodejs,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  pnpm_12,
  fetchFromGitHub,
}:

let
  pnpm = pnpm_12;

  inherit (import ./sources.nix { inherit fetchFromGitHub; })
    pname
    version
    src
    pnpmDepsHash
    ;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "${pname}-web";
  inherit src version;

  sourceRoot = "${finalAttrs.src.name}/web";

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm
  ];

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;
    # This may be different than pkgs.pnpm

    hash = "sha256-h0OX94UIwFDIJ+FyRbV1MfhLvKZ4/H190tStPM7amz8=";
  };

  postPatch = ''
    NL=$'\n'
    LINE_BEFORE_HOST='allowedHosts: ["login.example.com", ...allowedHosts],'

    substituteInPlace ./vite.config.ts \
      --replace-fail 'outDir: "../internal/server/public_html"' 'outDir: "dist"' \
      --replace-fail "$LINE_BEFORE_HOST" "$LINE_BEFORE_HOST$NL"'            host: "127.0.0.1",'
  '';

  postBuild = ''
    pnpm run build
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    mv dist $out/share/authelia-web

    runHook postInstall
  '';

  # (node:24500) Warning: File descriptor 19 closed but not opened in unmanaged mode
  # (node:24500) Warning: File descriptor 19 opened in unmanaged mode twice
  meta.broken = stdenv.hostPlatform.isDarwin;
})
