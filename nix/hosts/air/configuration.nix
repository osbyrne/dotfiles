{
  config,
  lib,
  pkgs,
  username,
  dotfilesDirectory,
  ...
}:
let
  airSecretsFile = ../../../secrets/hosts/air/secrets.yaml;
  hasAirSecrets = builtins.pathExists airSecretsFile;
in
{
  networking = {
    hostName = "air";
    networkmanager.enable = true;

    # Allow Tailscale & Rayfish mesh traffic while keeping LAN firewall enabled
    firewall = {
      enable = true;
      checkReversePath = "loose";
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ config.services.tailscale.port ];
    };
  };

  # UEFI bootloader
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  # Headless laptop dev box + Chromium/Playwright/Puppeteer screenshot stack
  services.headless-dev.enable = true;

  # Remote access via Tailscale + Rayfish
  services.tailscale = {
    enable = true;
    openFirewall = true;
    extraUpFlags = [
      "--hostname=air"
      "--ssh"
    ];
    extraSetFlags = [
      "--operator=${username}"
    ];
    authKeyFile = lib.mkIf hasAirSecrets config.sops.secrets.tailscale_authkey.path;
  };

  services.rayfish.enable = true;

  # Persistent journald logs with bounded retention
  services.journald.settings.Journal = {
    Storage = "persistent";
    MaxRetentionSec = "30day";
    SystemMaxUse = "500M";
  };

  # Point `nh os switch` at this repository once cloned on `air`
  programs.nh.flake = "${config.users.users.${username}.home}/${dotfilesDirectory}";

  # Optional sops-nix host secrets (activated once secrets/hosts/air/secrets.yaml is created)
  sops = lib.mkIf hasAirSecrets {
    defaultSopsFile = airSecretsFile;
    secrets.tailscale_authkey = { };
  };

  programs.zsh.enable = true;

  users.users.${username} = {
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
    ];
  };

  home-manager.users.${username} = ../../users/${username}/home-linux.nix;

  # NEVER mutate after initial install
  system.stateVersion = "26.11";
}
