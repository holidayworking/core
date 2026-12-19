{
  lib,
  sources,
  stdenvNoCC,
  undmg,
  ...
}:
stdenvNoCC.mkDerivation {
  inherit (sources.kiri) pname version src;

  # Prebuilt, signed app bundle: skip fixup so nothing rewrites its binaries.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    mv Kiri.app "$out/Applications/"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Small, fast container runtime that speaks the Docker API";
    homepage = "https://runkiri.com/";
    license = licenses.asl20;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };

  nativeBuildInputs = [ undmg ];

  sourceRoot = ".";
}
