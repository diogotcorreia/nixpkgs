{
  stdenvNoCC,
  openbao,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  pnpmBuildHook,
  pnpm_10,
  # https://github.com/openbao/openbao/issues/731
  nodejs-slim_22,
}:
let
  nodejs-slim = nodejs-slim_22;
  pnpm = pnpm_10.override { inherit nodejs-slim; };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = openbao.pname + "-ui";
  inherit (openbao) version src;
  sourceRoot = "${finalAttrs.src.name}/ui";

  nativeBuildInputs = [
    pnpmCacheConfigHook
    pnpmBuildHook
    pnpm
    nodejs-slim
  ];

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;

    hash = "sha256-te83ee6ESGcKzeAijdnjf5WKsPv0IpcS0rvwXpj/lCU=";
  };

  postConfigure = ''
    substituteInPlace .ember-cli \
      --replace-fail "../internal/http/web_ui" "$out"
  '';

  dontInstall = true;

  meta = (builtins.removeAttrs openbao.meta [ "mainProgram" ]) // {
    description = openbao.meta.description + " - web UI";
  };
})
