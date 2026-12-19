{
  gcc16Stdenv,
  cmake,
  ninja,
  kdePackages,
  qt6,
  fetchFromGitHub,
}: let
  repo = fetchFromGitHub {
    owner = "jaanonim";
    repo = "BibleRunner";
    rev = "90f15d47433e4fd4a0953a06f214ac3fe81ba77b";
    hash = "sha256-+L+Hnk+UP0Q9QnvXZwW+ZOT69cbJkU4m1x9e7gb6F+A=";
  };
in
  gcc16Stdenv.mkDerivation {
    name = "bible-runner";
    version = "1.0.0";

    src = "${repo}/src";

    nativeBuildInputs = [
      cmake
      ninja
      kdePackages.extra-cmake-modules
      qt6.wrapQtAppsHook
    ];

    buildInputs = [
      kdePackages.kcoreaddons
      kdePackages.ki18n
      kdePackages.kconfig
      kdePackages.krunner
      kdePackages.kio
      kdePackages.knotifications
      kdePackages.kcmutils
      kdePackages.kwidgetsaddons
      qt6.qtbase
    ];

    doCheck = true;
    checkPhase = "ctest";

    cmakeFlags = ["-GNinja" "-DBUILD_TESTING=ON"]; # C++20 modules need Ninja
  }
