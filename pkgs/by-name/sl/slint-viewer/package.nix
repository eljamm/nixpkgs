{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,

  pkg-config,
  protobuf,
  python3,

  fontconfig,
  libGL,
  libinput,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  qt6,
  rust-jemalloc-sys,
  seatd,
  udev,
  vulkan-loader,
  wayland,

  nix-update-script,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "slint-viewer";
  version = "1.19.0";

  src = fetchFromGitHub {
    owner = "slint-ui";
    repo = "slint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IVBiKEQsPgdnEVVgvEOC/6cOFOtdvIm0lUS/RhSEKSY=";
  };

  cargoHash = "sha256-5SAXsaKRxITsGHjE3iZkF10cdAonr6h36BOJDVInW38=";

  # fails on `dep:serde`
  auditable = false;

  buildInputs = [
    fontconfig
    fontconfig
    libGL
    libinput
    libxkbcommon
    qt6.qtbase
    qt6.qtsvg
    rust-jemalloc-sys
    seatd
    udev
    vulkan-loader
  ];

  buildFeatures = [ "gettext" ];

  nativeBuildInputs = [
    pkg-config
    protobuf
    python3
    qt6.wrapQtAppsHook
    rustPlatform.bindgenHook
  ];

  # Wayland and X11 libs are required at runtime since winit uses dlopen
  # (stolen from the surfer package)
  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libx11
    libxcursor
    libxi
    libxkbcommon
    wayland
  ];

  # Tests attempt to download skia binaries
  doCheck = false;
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Viewer for .slint files from the Slint Project";
    mainProgram = "slint-viewer";
    homepage = "https://github.com/slint-ui/slint";
    changelog = "https://github.com/slint-ui/slint/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ dtomvan ];
    teams = with lib.teams; [ ngi ];
  };
})
