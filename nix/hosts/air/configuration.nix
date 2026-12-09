{
  config,
  pkgs,
  username,
  dotfilesDirectory,
  ...
}:
{
  imports = [
    ./lid.nix
    ./macbook-wifi.nix
  ];

  networking = {
    hostName = "air";
    networkmanager.enable = true;

    # Allow Rayfish mesh traffic while keeping LAN firewall enabled
    firewall = {
      enable = true;
      checkReversePath = "loose";
      trustedInterfaces = [ "rayfish0" ];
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

  # MacBook Air thermal/fan management
  services.mbpfan.enable = true;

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
