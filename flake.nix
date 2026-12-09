{
  description = "osbyrne multi-host dotfiles (macOS nix-darwin + NixOS + Home Manager + sops-nix)";

  inputs = {
    nixpkgs-stable.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    # Temporary pin until rayfish 0.5.21 reaches nixos-26.11 / nixos-unstable
    nixpkgs-pr561773.url = "github:NixOS/nixpkgs/pull/561773/head";

    determinate = {
      url = "github:DeterminateSystems/determinate";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    schemas-evaluator = {
      url = "github:Malix-Labs/Nix_Schemas-Evaluator";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    systems.url = "github:nix-systems/default";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-stable";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };

    # Keeps its own pinned nixpkgs so Hermes's uv2nix/patchelf patches match
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
    };
  };

  nixConfig = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    lint-url-literals = "warn";
    log-lines = 50;

    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://install.determinate.systems"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "cache.flakehub.com-4:Asi8qIv291s0aYLyH6IOnr5Kf6+OF14WVjkE6t3xMio="
    ];
  };

  outputs =
    inputs@{ flake-parts, ... }:
    let
      nixpkgs-chosen = inputs.nixpkgs-stable;

      username = "osbyrne";
      dotfilesDirectory = "code/osbyrne/dotfiles";

      # SSH public keys authorized on NixOS hosts.
      sshAuthorizedKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICvtEiOyxmPTCmfIcz8fO0iBcbIUZw0LLc6ctahhd+UQ osbyrne@water"
      ];

      # Shared Nix daemon settings (avoiding top-level `rec` on the flake attrset)
      nixConfig = {
        extra-experimental-features = [
          "nix-command"
          "flakes"
          "pipe-operators"
        ];
        log-lines = 50;
        extra-substituters = [
          "https://nix-community.cachix.org"
        ];
        extra-trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
      };

      specialArgs = inputs // {
        inherit
          nixConfig
          nixpkgs-chosen
          username
          dotfilesDirectory
          sshAuthorizedKeys
          ;
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.treefmt-nix.flakeModule
        inputs.git-hooks.flakeModule
      ];

      systems = import inputs.systems;

      perSystem =
        {
          config,
          inputs',
          pkgs,
          ...
        }:
        {
          _module.args.pkgs = inputs'.nixpkgs-stable.legacyPackages;

          treefmt.programs = {
            nixfmt.enable = true;
            deadnix.enable = true;
            statix.enable = true;
          };

          pre-commit.settings.hooks.treefmt.enable = true;

          packages = {
            rayfish = pkgs.rayfish or inputs'.nixpkgs-pr561773.legacyPackages.rayfish;

            flash-nixos-iso = pkgs.writeShellApplication {
              name = "flash-nixos-iso";
              runtimeInputs = with pkgs; [
                coreutils
              ];
              text = builtins.readFile ./scripts/flash-nixos-iso.sh;
            };
          };

          devShells.default = pkgs.mkShell {
            inputsFrom = [ config.pre-commit.devShell ];
            packages = with pkgs; [
              sops
              age
              ssh-to-age
              nh
              nixfmt
              deadnix
              statix
              nil
              nixd
            ];
            shellHook = ''
              ${config.pre-commit.shellHook}
            '';
          };
        };

      flake = {
        overlays.default = final: prev: {
          rayfish =
            prev.rayfish or inputs.nixpkgs-pr561773.legacyPackages.${final.stdenv.hostPlatform.system}.rayfish;
        };

        darwinConfigurations.water = inputs.nix-darwin.lib.darwinSystem {
          inherit specialArgs;
          modules = [
            inputs.determinate.darwinModules.default
            inputs.sops-nix.darwinModules.sops
            inputs.home-manager.darwinModules.home-manager

            ./nix/modules/common/base.nix
            ./nix/modules/common/home-manager.nix
            ./nix/modules/darwin/base.nix
            ./nix/hosts/water/configuration.nix
          ];
        };

        nixosConfigurations.air = nixpkgs-chosen.lib.nixosSystem {
          inherit specialArgs;
          modules = [
            inputs.disko.nixosModules.disko
            inputs.sops-nix.nixosModules.sops
            inputs.home-manager.nixosModules.home-manager
            inputs.nixos-hardware.nixosModules.common-cpu-intel
            inputs.nixos-hardware.nixosModules.common-pc-laptop
            inputs.nixos-hardware.nixosModules.common-pc-ssd
            inputs.hermes-agent.nixosModules.default

            ./nix/modules/common/base.nix
            ./nix/modules/common/home-manager.nix
            ./nix/modules/nixos/base.nix
            ./nix/modules/nixos/headless-dev.nix
            ./nix/modules/nixos/rayfish.nix
            ./nix/modules/nixos/hermes.nix

            ./nix/hosts/air/disko.nix
            ./nix/hosts/air/hardware-configuration.nix
            ./nix/hosts/air/configuration.nix
          ];
        };
      };
    };
}
