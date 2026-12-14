{
  config,
  lib,
  pkgs,
  username,
  dotfilesDirectory,
  ...
}:
let
  tailscaleAuthKeyFile = ../../../secrets/hosts/air/tailscale_authkey.age;
  hasTailscaleAuthKey = builtins.pathExists tailscaleAuthKeyFile;
in
{
  imports = [
    ./lid.nix
    ./macbook-wifi.nix
  ];

  networking = {
    hostName = "air";
    networkmanager.enable = true;

    # Allow Tailscale mesh traffic while keeping LAN firewall enabled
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

  # French MacBook Air AZERTY console keyboard
  console.keyMap = "mac-fr";

  # Headless server: disable FaceTime HD webcam driver (also avoids nixos-hardware/apple mkDefault allowUnfree unwrap bug)
  hardware.facetimehd.enable = false;

  # Split-DNS integration for .ray Magic DNS
  services.resolved.enable = true;

  services.rayfish = {
    enable = true;
    openFirewall = true;
  };

  # Remote access via Tailscale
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
    authKeyFile = lib.mkIf hasTailscaleAuthKey config.age.secrets.tailscale_authkey.path;
  };

  age.secrets = lib.mkIf hasTailscaleAuthKey {
    tailscale_authkey.rekeyFile = tailscaleAuthKeyFile;
  };

  # Local LAN discovery (air.local) for recovery alongside Rayfish
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    settings.publish = {
      "disable-publishing" = false;
      publish-addresses = true;
    };
  };

  # Persistent journald logs with bounded retention
  services.journald.settings.Journal = {
    Storage = "persistent";
    MaxRetentionSec = "30day";
    SystemMaxUse = "500M";
  };

  # Point `nh os switch` at this repository once cloned on `air`
  programs.nh.flake = "${config.users.users.${username}.home}/${dotfilesDirectory}";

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
