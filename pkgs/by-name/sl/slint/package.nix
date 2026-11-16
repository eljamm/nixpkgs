{
  lib,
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
  stdenv,
  udev,
  vulkan-loader,
  wayland,

  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "slint";
  version = "1.19.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "slint-ui";
    repo = "slint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IVBiKEQsPgdnEVVgvEOC/6cOFOtdvIm0lUS/RhSEKSY=";
  };

  cargoHash = "sha256-5SAXsaKRxITsGHjE3iZkF10cdAonr6h36BOJDVInW38=";

  # cargo-auditable fails on `dep:serde`.
  auditable = false;

  nativeBuildInputs = [
    pkg-config
    protobuf
    python3
    qt6.wrapQtAppsHook
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    fontconfig
    libinput
    libxkbcommon
    qt6.qtbase
    rust-jemalloc-sys
    seatd
    udev
    vulkan-loader
  ]
  ++ lib.optionals stdenv.buildPlatform.isLinux [
    qt6.qtwayland
    wayland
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

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Declarative GUI toolkit to build native user interfaces";
    homepage = "https://github.com/slint-ui/slint";
    changelog = "https://github.com/slint-ui/slint/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
