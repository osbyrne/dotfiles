{
  stdenvNoCC,
  fetchurl,
  installShellFiles,
}:
let
  version = "0.5.21";

  sources = {
    x86_64-linux = {
      asset = "ray-linux-x86_64-musl";
      sha256 = "82a18d9d0cbf1b48417ec48c3c8a9487336429eb65d3c42535927cdafdccb4b4";
    };
    aarch64-linux = {
      asset = "ray-linux-aarch64-musl";
      sha256 = "49e0e1282918b1ddccb3f8afd86c146d22a1ac14fc4467f85772a174328e75b2";
    };
    aarch64-darwin = {
      asset = "ray-macos-aarch64";
      sha256 = "aaac175f41ab7bf7290508676cd6cf9f9b1dac4382f942d3cceab914818ba9fb";
    };
    x86_64-darwin = {
      asset = "ray-macos-x86_64";
      sha256 = "d652f491dcef46dfb5857919464502182fe5ef698193ce9ded92ca5489459f88";
    };
  };

  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "Unsupported platform for rayfish: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "rayfish";
  inherit version;

  src = fetchurl {
    url = "https://github.com/rayfish/rayfish/releases/download/v${version}/${source.asset}";
    inherit (source) sha256;
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [ installShellFiles ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/ray"
    runHook postInstall
  '';

  meta = {
    description = "P2P mesh VPN powered by iroh";
    homepage = "https://rayfish.xyz";
    mainProgram = "ray";
    platforms = builtins.attrNames sources;
  };
}
