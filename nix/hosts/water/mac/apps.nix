{ pkgs }:
let
  app = name: version: url: sha256: tool:
    pkgs.stdenvNoCC.mkDerivation {
      pname = pkgs.lib.toLower name;
      inherit version;
      src = pkgs.fetchurl { inherit url sha256; };
      nativeBuildInputs = [ tool ];
      sourceRoot = ".";
      dontFixup = true;
      installPhase = ''
        mkdir -p "$out/Applications"
        cp -R "${name}.app" "$out/Applications/"
      '';
    };
in {
  hex = app "Hex" "3.9.0"
    "https://github.com/anomalyco/hex/releases/download/v3.9.0/hex-3.9.0-macos-arm64.zip"
    "b6f6be4165629af5dc927a53d9740f1796a7aa64f13ca02845a89443d8e4bcb6" pkgs.unzip;
  motrix = app "Motrix" "2.6.0"
    "https://github.com/agalwood/Motrix/releases/download/v2.6.0/Motrix-2.6.0-arm64.dmg"
    "7f0e45070bca742b02f2b7c1ba7ee0f807b1e371a64de98b6798083c2490846f" pkgs.undmg;
  tinycast = app "Tinycast" "0.19.1"
    "https://github.com/abue-ammar/tinycast/releases/download/v0.19.1/Tinycast-0.19.1.zip"
    "847eeaf6223fa055624695ac2a5f5d3d4cd900b7a35179d27fb997607827e0b7" pkgs.unzip;
}
