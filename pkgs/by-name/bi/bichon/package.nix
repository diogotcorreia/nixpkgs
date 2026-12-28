{
  lib,
  fetchFromGitHub,
  rustPlatform,
  fetchPnpmCache,
  pnpm_11,
  pnpmCacheConfigHook,
  nodejs,
  aws-lc,
  openssl,
  zstd,
  pkg-config,
  versionCheckHook,
  nix-update-script,
}:
let
  pnpm = pnpm_11;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bichon";
  version = "2.4.6";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rustmailer";
    repo = "bichon";
    tag = finalAttrs.version;
    hash = "sha256-2PftskqFAKFktaVjsIf1/2otU9fABEZ4bKdw0DKJtVw=";
  };

  cargoHash = "sha256-vdz6NcRXT9LdT80FrH8ZxkVPc4sx3qWmzNJzd6+QyKM=";

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname version src;

    sourceRoot = "${finalAttrs.src.name}/web";

    hash = "sha256-7c868JSDf3VjyBAwtmN5D3uvAJ7pWo1+5nLIogyIdhQ=";
  };
  pnpmRoot = "web";

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pnpm
    pkg-config
  ];

  buildInputs = [
    aws-lc
    openssl
    zstd
  ];

  env.GIT_HASH = finalAttrs.src.rev;

  preBuild = ''
    # Build web frontend before rust build
    pushd web
    pnpm run build
    popd

    # Just sets the GIT_HASH variable for builds, we set it above so we don't need git
    rm crates/server/build.rs
  '';

  # The tests are flaky and some require the network
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  # `bichon-server` doesn't have a `--version` option but `bichon-cli` does.
  versionCheckProgram = "${placeholder "out"}/bin/bichon-cli";

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/rustmailer/bichon/releases/tag/${finalAttrs.version}";
    description = "Lightweight, high-performance Rust email archiver with WebUI";
    homepage = "https://github.com/rustmailer/bichon";
    license = with lib.licenses; [ agpl3Only ];
    maintainers = with lib.maintainers; [ pyrox0 ];
    mainProgram = "bichon-server";
    platforms = lib.platforms.linux;
  };
})
