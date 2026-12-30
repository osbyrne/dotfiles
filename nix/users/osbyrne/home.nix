{
  config,
  pkgs,
  username,
  ssh,
  ragenix,
  agenix-rekey,
  nix-index-database,
  ...
}:
{
  imports = [
    ragenix.homeManagerModules.default
    agenix-rekey.homeManagerModules.default
    nix-index-database.homeModules.nix-index
  ];

  age.rekey = {
    masterIdentities = [
      {
        identity = "${config.home.homeDirectory}/${ssh.dir}/master";
        pubkey = ssh.identities.master;
      }
    ];
    storageMode = "local";
    localStorageDir = ../../../secrets/rekeyed/users/${username};
  };

  home = {
    inherit username;
    # NEVER mutate after initial install
    stateVersion = "26.11";

    packages = with pkgs; [
      rage
      ragenix
      age
      ssh-to-age
      ripgrep
      fd
      jq
      tmux
      nh
      nixfmt
      deadnix
      statix
    ];
  };

  programs = {
    home-manager.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    nix-index = {
      enable = true;
      package = nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-small-db;
    };
    nix-index-database.comma.enable = true;

    btop.enable = true;

    gh.enable = true;

    git = {
      enable = true;
      ignores = [
        ".DS_Store"
        ".AppleDouble"
        ".LSOverride"
        "._*"
        ".direnv/"
        ".envrc.local"
        ".pre-commit-config.yaml"
        ".jj/"
      ];
      settings = {
        user = {
          name = ''Oscar "osbyrne" Byrne'';
          email = "osbyrne1@gmail.com";
        };
        init.defaultBranch = "trunk";
        pull.rebase = "merges";
        rebase = {
          autoSquash = true;
          autoStash = true;
        };
        merge.autoStash = true;
        rerere = {
          enabled = true;
          autoUpdate = true;
        };
        push = {
          default = "simple";
          autoSetupRemote = true;
        };
        diff = {
          algorithm = "histogram";
          colorMoved = "dimmed-zebra";
        };
        fetch = {
          all = true;
          prune = true;
          pruneTags = true;
        };
      };
    };

    jujutsu = {
      enable = true;
      settings = {
        user = {
          name = ''Oscar "osbyrne" Byrne'';
          email = "osbyrne1@gmail.com";
        };
        ui = {
          editor = "edit";
        };
      };
    };
  };
}
