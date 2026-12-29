{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmCache,
  makeWrapper,
  nodejs,
  pnpm_11,
  pnpmCacheConfigHook,
  python3,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "ansible-language-server";
  version = finalAttrs.vscodeAnsibleVersion;

  __structuredAttrs = true; # Language server version from the repo at packages/ansible-language-server/package.json is stuck at 0.0.0
  vscodeAnsibleVersion = "26.11.0"; # vscode-ansible version

  src = fetchFromGitHub {
    owner = "ansible";
    repo = "vscode-ansible";
    tag = "v${finalAttrs.vscodeAnsibleVersion}";
    hash = "sha256-p+0GHLQDMnSLKq8fvI7RM+P2V8EHnyyyS16ypFbjwqo=";
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs
    pnpmCacheConfigHook
    pnpm_11
  ];

  pnpmWorkspaces = [ "@ansible/ansible-language-server" ];
  mitmCache = fetchPnpmCache {
    inherit (finalAttrs)
      pnpmWorkspaces
      pname
      version
      src
      ;

    hash = "sha256-P8fr/TAnDxw9S/7YSSTEBXy7AMBDRZiQ2UC7pZJfWOM=";
  };

  buildPhase = ''
    runHook preBuild
    pnpm --filter=@ansible/ansible-language-server run build:dist
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/node_modules/ansible-language-server
    mkdir -p $out/bin

    mv packages/ansible-language-server/dist/* $out/lib/node_modules/ansible-language-server/

    makeWrapper ${lib.getExe nodejs} $out/bin/ansible-language-server \
      --prefix PATH : ${python3}/bin \
      --add-flags "$out/lib/node_modules/ansible-language-server/server.cjs" \
      --set NODE_PATH "$out/lib/node_modules/"
    runHook postInstall
  '';

  meta = {
    changelog = "https://github.com/ansible/vscode-ansible/releases/tag/v${finalAttrs.vscodeAnsibleVersion}";
    description = "Ansible Language Server";
    mainProgram = "ansible-language-server";
    homepage = "https://github.com/ansible/vscode-ansible";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dtvillafana
      robsliwi
    ];
  };
})
