{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.headless-dev;
in
{
  options.services.headless-dev = {
    enable = lib.mkEnableOption "headless laptop server dev box with web/DOM screenshot support";
  };

  config = lib.mkIf cfg.enable {
    # Headless laptop power policy: never suspend/hibernate on lid close or idle
    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
      IdleAction = "ignore";
    };

    systemd.targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };

    # Reboot automatically on kernel panic so headless box recovers unattended
    boot.kernelParams = [ "panic=10" ];

    # Dynamic linker shim for prebuilt dev/browser/Node/Playwright/Electron binaries
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        openssl
        curl
        expat
        glib
        dbus
        nspr
        nss
        atk
        at-spi2-atk
        at-spi2-core
        cups
        libdrm
        libgbm
        mesa
        libxkbcommon
        pango
        cairo
        gdk-pixbuf
        gtk3
        alsa-lib
        systemd
        libxcb
        libx11
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxrandr
        libxcursor
        libxi
        libxrender
        libxtst
        libxscrnsaver
        fontconfig
        freetype
      ];
    };

    # Complete font coverage so headless webpage / DOM node screenshots render crisply
    fonts = {
      enableDefaultPackages = true;
      fontconfig.enable = true;
      packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        liberation_ttf
        dejavu_fonts
        inter
        nerd-fonts.fira-code
      ];
    };

    # Point Puppeteer / Playwright / headless Chrome tooling to system Chromium
    environment.sessionVariables = {
      CHROME_BIN = "${pkgs.chromium}/bin/chromium";
      CHROMIUM_BIN = "${pkgs.chromium}/bin/chromium";
      PUPPETEER_EXECUTABLE_PATH = "${pkgs.chromium}/bin/chromium";
      PUPPETEER_SKIP_CHROMIUM_DOWNLOAD = "true";
      PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
      PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH = "${pkgs.chromium}/bin/chromium";
    };

    environment.systemPackages = with pkgs; [
      # Headless browser & virtual display for web / DOM node screenshots
      chromium
      xvfb-run

      # Core dev toolchains & runtimes
      nodejs_22
      pnpm
      bun
      python3
      gcc
      gnumake
      pkg-config

      # Everyday headless server / CLI dev utilities
      tmux
      btop
      ripgrep
      fd
      jq
      curl
      wget
      unzip
      gnutar
      sops
      age
      ssh-to-age
      nixd
      nil
      nixfmt
      vim
      helix
    ];
  };
}
