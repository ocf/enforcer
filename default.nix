{
  lib,
  pkgs,
}:

let
  pythonEnv = pkgs.python314.withPackages (
    ps: with ps; [
      ocflib
      pycups
      pymysql
      requests
      pypdf
    ]
  );

in
pkgs.stdenvNoCC.mkDerivation {
  pname = "ocf-enforcer";
  version = "1.0.0";
  src = ./enforcer;

  nativeBuildInputs = [ pkgs.makeWrapper ];
  buildInputs = [ pythonEnv ];

  dontBuild = true;

  installPhase = ''
    mkdir -p $out/bin
    mkdir -p $out/lib/ocf-enforcer

    cp * $out/lib/ocf-enforcer/

    makeWrapper ${lib.getExe pythonEnv} $out/bin/ocf-enforcer \
      --add-flags "$out/lib/ocf-enforcer/main.py" \
      --prefix PYTHONPATH : "$out/lib/ocf-enforcer"
  '';

  meta.mainProgram = "ocf-enforcer";
}
