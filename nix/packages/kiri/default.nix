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
    description = "Container runtime compatible with the Docker CLI, Compose and buildx";
    homepage = "https://runkiri.com/";
    license = licenses.unfree;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };

  nativeBuildInputs = [ undmg ];

  sourceRoot = ".";
}
