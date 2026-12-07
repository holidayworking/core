{
  lib,
  sources,
  stdenvNoCC,
  unzip,
  ...
}:
stdenvNoCC.mkDerivation {
  inherit (sources.tinycast) pname version src;

  # Prebuilt, signed app bundle: skip fixup so nothing rewrites its binaries.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    mv Tinycast.app "$out/Applications/"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Native macOS launcher with hotkeys and clipboard history";
    homepage = "https://tinycast.dev/";
    license = licenses.agpl3Plus;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };

  nativeBuildInputs = [ unzip ];

  sourceRoot = ".";
}
