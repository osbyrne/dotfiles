{ lockFile ? ../../../../flake.lock }:
let
  lock = (builtins.fromJSON (builtins.readFile lockFile)).nodes;
  pin = lock.${lock.root.inputs.nixpkgs-unstable}.locked;
  pkgs = import (builtins.fetchTarball { inherit (pin) url; sha256 = pin.narHash; }) {
    system = "aarch64-darwin";
    overlays = [];
    config = { allowUnfree = true; android_sdk.accept_license = true; };
  };
  fonts = pkgs.writeText "water-fonts.conf" ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include>${pkgs.fontconfig.out}/etc/fonts/fonts.conf</include>
      <dir>/System/Library/Fonts</dir>
      <dir>/Library/Fonts</dir>
      <dir>~/Library/Fonts</dir>
      <include ignore_missing="yes" prefix="xdg">fontconfig/fonts.conf</include>
    </fontconfig>
  '';
  apps = import ./apps.nix { inherit pkgs; };
  utilities = with pkgs; map lib.getBin [
    brotli c-ares dav1d fontconfig fribidi gettext
    giflib glib gnutls gpgme harfbuzz jbig2dec
    libjpeg_turbo lame leptonica libdatrie libgcrypt libgpg-error
    libidn libidn2 libpng libsolv libtasn1 libtiff
    libvmaf lcms2 lua lz4 mpg123 nettle
    nss openjpeg openssl_4_1 p11-kit pango pcre2
    pinentry-curses rpm sdl2-compat simdutf svt-av1 libwebp
    x264 x265 xz zstd
  ];
  tools = with pkgs; {
    "bun" = bun;
    "direnv" = direnv;
    "envchain" = envchain;
    "fclones" = fclones;
    "fd" = fd;
    "ffmpeg" = ffmpeg-full;
    "gh" = gh;
    "ghostscript" = ghostscript;
    "git" = git;
    "git-filter-repo" = git-filter-repo;
    "gnupg" = gnupg;
    "icarus-verilog" = iverilog;
    "jj" = jujutsu;
    "jq" = jq;
    "kubernetes-cli" = lib.hiPrio kubectl;
    "mailpit" = mailpit;
    "micromamba" = micromamba;
    "minikube" = minikube;
    "mole" = mole-cleaner;
    "msedit" = msedit;
    "node" = nodejs_26;
    "nushell" = nushell;
    "opencode" = opencode;
    "openjdk@17" = jdk17;
    "rclone" = rclone;
    "ripgrep" = ripgrep;
    "sd" = sd;
    "turso" = turso-cli;
    "tuxedo" = tuxedo;
    "typst" = typst;
    "uutils-coreutils" = uutils-coreutils;
    "yt-dlp" = yt-dlp;
    "android-commandlinetools" = (androidenv.composeAndroidPackages { platformVersions = []; buildToolsVersions = []; includeEmulator = false; includeNDK = false; }).androidsdk;
    "git-credential-manager" = git-credential-manager;
    "poppler-utils" = poppler-utils;
    "pinentry" = pinentry_mac;
    "sqlite" = sqlite;
    "sqld" = sqld;
    "tesseract" = tesseract;
    inherit bashInteractive deno curl-impersonate pkgconf;
    # Use the pip wheel bundled with this Python release.
    python = runCommand "water-python" {} ''
      ${python315}/bin/python3 -m venv "$out"
    '';
  };
in pkgs.buildEnv {
  name = "water-tools";
  paths = utilities ++ builtins.attrValues tools ++ builtins.attrValues apps ++ [
    pkgs.maple-mono.variable pkgs.maple-mono.NF-unhinted
    pkgs.ffmpeg-full.lib pkgs.ffmpeg-full.dev pkgs.libpng.dev
  ];
  pathsToLink = [ "/bin" "/Applications" "/share/fonts" "/share/man" "/lib/pkgconfig" ];
  postBuild = ''
    mkdir -p "$out/lib"
    ln -s ${fonts} "$out/fonts.conf"
    ln -s ${tools.python}/pyvenv.cfg "$out/pyvenv.cfg"
    ln -s ${tools.python}/lib/python3.15 "$out/lib/python3.15"
    ln -s ${pkgs.python315}/bin/python*-config "$out/bin/"
    ln -s ${pkgs.ffmpeg-full.dev}/include "$out/include"
    ln -s ${pkgs.ffmpeg-full.lib}/lib/*.dylib "$out/lib/"
    ln -s ${tools.android-commandlinetools}/libexec/android-sdk "$out/android-sdk"
    ln -s ${tools."openjdk@17"} "$out/jdk"
    ln -s "$out/Applications/Hex.app/Contents/MacOS/hex" "$out/bin/hex"
    ln -s pkgconf "$out/bin/pkg-config"
    if [ ! -e "$out/bin/dx" ]; then ln -s deno "$out/bin/dx"; fi
    ln -s ${pkgs.python315}/bin/{idle3*,pydoc3*} "$out/bin/"
    ln -s micromamba "$out/bin/mamba"
    ln -s mo "$out/bin/mole"
    ln -sf pinentry-mac "$out/bin/pinentry"
    for cmd in "$out"/bin/uutils-*; do
      ln -s "$cmd" "$out/bin/uu-''${cmd##*/uutils-}"
    done
  '';
}
