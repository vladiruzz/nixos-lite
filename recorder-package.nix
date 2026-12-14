# Build the local recorder checkout with its own locked Nixpkgs and SDK.
let
  source = builtins.getEnv "ELCARD_SOURCE";
  project = if source == "" then throw "ELCARD_SOURCE is missing" else builtins.getFlake source;
  system = builtins.currentSystem;
  pkgs = import project.inputs.nixpkgs { inherit system; };
  sdk = (builtins.getAttr system project.packages).lcard-sdk;
in
pkgs.stdenv.mkDerivation {
  pname = "elcard-recorder";
  version = "0.1.0";
  src = pkgs.lib.cleanSourceWith {
    src = pkgs.lib.cleanSource project.outPath;
    filter = path: type:
      let name = baseNameOf path; in
      !(type == "directory" && (name == "build" || pkgs.lib.hasPrefix "build-" name || name == ".git"))
      && name != "result";
  };
  nativeBuildInputs = [ pkgs.cmake pkgs.qt6.wrapQtAppsHook ];
  buildInputs = [ pkgs.qt6.qtbase sdk ];
  cmakeFlags = [
    "-DELCARD_WITH_E502=ON"
    "-DELCARD_WITH_QT=ON"
    "-DELCARD_TEST_NETWORK_EMULATOR=OFF"
  ];
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    export HOME="$(mktemp -d)"
    ctest --output-on-failure
    runHook postCheck
  '';
  installPhase = ''
    runHook preInstall
    install -Dm755 -t "$out/bin" elcard-gui elcard-record elcard-device \
      elcard-sim elcard-info elcard-view elcard-compare elcard-emulator
    runHook postInstall
  '';
  meta.mainProgram = "elcard-gui";
}
