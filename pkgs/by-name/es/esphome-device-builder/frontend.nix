{
  buildPythonPackage,
  fetchFromGitHub,
  nodejs,
  fetchPnpmCache,
  pnpmCacheConfigHook,
  pnpm_11,
  pyprojectVersionPatchHook,
  setuptools,
  meta,
}:
let
  pnpm = pnpm_11;
in
buildPythonPackage (finalAttrs: {
  pname = "esphome-device-builder-frontend";
  version = "0.1.387";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "esphome";
    repo = "device-builder-frontend";
    tag = finalAttrs.version;
    hash = "sha256-f4g7f7Dk2GF90W/pGIO/HYxLyUCVLkTCICYoh6F+e0M=";
  };

  mitmCache = fetchPnpmCache {
    inherit (finalAttrs) pname src;

    hash = "sha256-MqOYPQYCWKG+c79TpyVB3410D8GZL/9GWAO94nEOhbA=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmCacheConfigHook
    pyprojectVersionPatchHook
    pnpm
  ];

  build-system = [
    setuptools
  ];

  preBuild = ''
    pnpm run build
  '';

  pythonImportsCheck = [
    "esphome_device_builder_frontend"
  ];

  meta = meta // {
    description = "Frontend for the ESPHome Device Builder";
    homepage = "https://github.com/esphome/device-builder-frontend";
    changelog = "https://github.com/esphome/device-builder/releases/tag/${finalAttrs.src.tag}";
  };
})
