{
  lib,
  buildGoModule,
  fetchFromGitHub,
  fetchPnpmCache,
  makeWrapper,
  net-tools,
  nodejs,
  pnpm_10,
  pnpmCacheConfigHook,
  stdenvNoCC,
}:

let
  pnpm = pnpm_10;

  version = "0.63.17";

  src = fetchFromGitHub {
    owner = "pommee";
    repo = "goaway";
    tag = "v${version}";
    hash = "sha256-cRx7XN8eaxqqI5+CWF93U4rgP8sH3HY4MPOA6VtqXK8=";
  };

  goaway-web = stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "goaway-web";
    inherit version src;

    mitmCache = fetchPnpmCache {
      inherit (finalAttrs) pname version src;

      sourceRoot = "${finalAttrs.src.name}/client";

      hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
    };

    pnpmRoot = "client";

    nativeBuildInputs = [
      nodejs
      pnpmCacheConfigHook
      pnpm
    ];

    buildPhase = ''
      runHook preBuild

      pnpm -C client build

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      cp -r client/dist $out

      runHook postInstall
    '';

  });
in
buildGoModule (finalAttrs: {
  pname = "goaway";
  inherit
    version
    src
    goaway-web
    ;

  vendorHash = "sha256-tSTvySLBo9cM9+Ul45TrGDruTllE/HWLdYmzqMDIYEQ=";

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.src.tag}"
    "-X=main.commit=${finalAttrs.src.tag}"
    "-X=main.date=1970-01-01T00:00:00Z"
  ];

  preBuild = ''
    rm -rf client/dist
    cp -r ${goaway-web} client/dist
  '';

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/goaway \
     --prefix PATH : $out/bin:${lib.makeBinPath [ net-tools ]}
  '';

  meta = {
    description = "Lightweight DNS sinkhole written in Go with a modern dashboard client";
    homepage = "https://github.com/pommee/goaway";
    changelog = "https://github.com/pommee/goaway/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "goaway";
  };
})
