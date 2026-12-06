{
  lib,
  channels,
  nixpkgs-chosen,
  nixConfig,
  username,
  sshAuthorizedKeys,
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

  # Derive host sops-nix age key automatically from the NixOS SSH ed25519 host key
  sops.age.sshKeyPaths = lib.mkDefault [ "/etc/ssh/ssh_host_ed25519_key" ];

  users.users.root.openssh.authorizedKeys.keys = sshAuthorizedKeys;

  users.users.${username} = {
    isNormalUser = true;
    uid = 1000;
    description = "Oscar Byrne";
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = sshAuthorizedKeys;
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
