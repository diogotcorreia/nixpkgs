{
  lib,
  fetchFromGitHub,
  buildGoModule,
  enableWebui ? true,
  pnpm_11,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  nodejs,
  nixosTests,
}:
buildGoModule rec {
  pname = "rmfakecloud";
  version = "0.0.32";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ddvk";
    repo = "rmfakecloud";
    tag = "v${version}";
    hash = "sha256-ioro1E6eM9G5912gI2+QMyFZmNi7/+DETIZFUBnhhFw=";
  };

  vendorHash = "sha256-A+y63w+sEleXFh4ZHgFo1IhsQ2KhqqKW4vRPi393atI=";

  # if using webUI build it
  # use env because of https://github.com/NixOS/nixpkgs/issues/358844
  env.pnpmRoot = "ui";
  env.mitmCache = fetchPnpmCache {
    inherit
      pname
      version
      src
      ;
    sourceRoot = "${src.name}/ui";
    pnpmLock = "${src}/ui/pnpm-lock.yaml";

    hash = "sha256-U8aASm/hubmqRcDJelCcUeyAR1DWkwKQywqFEMMz7zY=";
  };
  preBuild = lib.optionalString enableWebui ''
    # using sass-embedded fails at executing node_modules/sass-embedded-linux-x64/dart-sass/src/dart
    rm -r ui/node_modules/sass-embedded ui/node_modules/.pnpm/sass-embedded*

    # avoid re-running pnpm i...
    touch ui/pnpm-lock.yaml

    make ui/dist
  '';
  nativeBuildInputs = lib.optionals enableWebui [
    nodejs
    pnpmCacheConfigHook
    pnpm_11
  ];

  # ... or don't embed it in the server
  postPatch = lib.optionalString (!enableWebui) ''
    sed -i '/go:/d' ui/assets.go
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.version=v${version}"
  ];

  passthru.tests.rmfakecloud = nixosTests.rmfakecloud;

  meta = {
    description = "Host your own cloud for the Remarkable";
    homepage = "https://ddvk.github.io/rmfakecloud/";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      martinetd
    ];
    mainProgram = "rmfakecloud";
  };
}
