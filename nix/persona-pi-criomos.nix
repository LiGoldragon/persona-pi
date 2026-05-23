{ pkgs, ... }:

pkgs.stdenvNoCC.mkDerivation {
  pname = "persona-pi-criomos";
  version = "0.1.0";

  src = ../pi-packages/persona-pi-criomos;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    packageRoot=$out/share/pi-packages/persona-pi-criomos
    mkdir -p "$packageRoot"
    cp -r . "$packageRoot/"

    runHook postInstall
  '';

  meta = {
    description = "CriomOS Persona-Pi local policy extension";
    license = pkgs.lib.licenses.mit;
  };
}
