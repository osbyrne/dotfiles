{
  config,
  lib,
  channels,
  nixpkgs-chosen,
  nixConfig,
  username,
  ssh,
  ...
}:
{
  services.userborn.enable = lib.mkDefault true;

  zramSwap = {
    enable = lib.mkDefault true;
    memoryPercent = lib.mkDefault 100;
  };

  boot = {
    loader.timeout = lib.mkDefault 1;
    tmp.useTmpfs = lib.mkDefault true;
    kernel.sysctl = {
      "kernel.yama.ptrace_scope" = lib.mkDefault 1;
      "fs.suid_dumpable" = lib.mkDefault 0;
    };
  };

  security = {
    protectKernelImage = lib.mkDefault true;
    sudo.wheelNeedsPassword = lib.mkDefault true;
  };

  time.timeZone = lib.mkDefault "Europe/Paris";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";

  programs.git.enable = lib.mkDefault true;

  programs.nh = {
    enable = lib.mkDefault true;
    clean = {
      enable = lib.mkDefault true;
      dates = lib.mkDefault "weekly";
      extraArgs = lib.mkDefault "--keep-since 2w --keep 10 --optimise";
    };
  };

  services.openssh = {
    enable = lib.mkDefault true;
    settings = {
      PasswordAuthentication = lib.mkDefault false;
      KbdInteractiveAuthentication = lib.mkDefault false;
      PermitRootLogin = lib.mkDefault "prohibit-password";
    };
  };

  age.rekey = {
    masterIdentities = [
      {
        identity = "/home/${username}/${ssh.dir}/master";
        pubkey = ssh.identities.master;
      }
    ];
    storageMode = "local";
    localStorageDir = ../../../secrets/rekeyed/${config.networking.hostName};
  }
  // lib.optionalAttrs ((ssh.hosts.${config.networking.hostName} or "") != "") {
    hostPubkey = ssh.hosts.${config.networking.hostName};
  };

  users.users.root.openssh.authorizedKeys.keys = [ ssh.identities.master ];

  users.users.${username} = {
    isNormalUser = true;
    uid = 1000;
    description = "Oscar Byrne";
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [ ssh.identities.master ];
  };

  nix = {
    daemonCPUSchedPolicy = lib.mkDefault "batch";

    registry = {
      nixpkgs = lib.mkForce { flake = nixpkgs-chosen; }; # Override Determinate default
    }
    // lib.concatMapAttrs (name: channel: {
      "nixpkgs-${name}".flake = channel.flake;
      "nixpkgs-${name}-latest".to = {
        type = "tarball";
        url = "https://channels.nixos.org/${channel.branch}/nixexprs.tar.xz";
      };
    }) channels;

    settings = nixConfig // {
      auto-optimise-store = lib.mkDefault true;
      builders-use-substitutes = lib.mkDefault true;
      use-xdg-base-directories = lib.mkDefault true;
      extra-trusted-users = [ "@wheel" ];

      # Reactive on-demand GC when disk space gets low
      min-free = lib.mkDefault (10 * 1024 * 1024 * 1024); # 10 GiB
      max-free = lib.mkDefault (25 * 1024 * 1024 * 1024); # 25 GiB
    };
  };

  systemd = {
    coredump.settings.Coredump.Storage = lib.mkDefault "none";
    services.nix-daemon.serviceConfig = {
      CPUWeight = lib.mkDefault 20;
      IOWeight = lib.mkDefault 20;
      MemoryHigh = lib.mkDefault "80%";
    };
  };
}
