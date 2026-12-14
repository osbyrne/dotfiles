rec # to pass `nixConfig` as an argument into `specialArgs`
{
  description = "osbyrne multi-host dotfiles (macOS nix-darwin + NixOS + Home Manager + ragenix/agenix-rekey)";

  inputs = {
    nixpkgs-stable.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # Temporary module pins until upstream services.rayfish PRs merge
    nixpkgs-pr601808 = {
      url = "github:NixOS/nixpkgs/pull/601808/head";
      flake = false;
    };
    nix-darwin-pr1953 = {
      url = "github:nix-darwin/nix-darwin/pull/1953/head";
      flake = false;
    };

    determinate = {
      url = "github:DeterminateSystems/determinate";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    ragenix = {
      url = "github:yaxitech/ragenix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    schemas-evaluator = {
      url = "github:Malix-Labs/Nix_Schemas-Evaluator";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    systems.url = "github:nix-systems/default";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-unstable";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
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
      nixpkgs-chosen = inputs.nixpkgs-unstable;

      username = "osbyrne";
      dotfilesDirectory = "code/osbyrne/dotfiles";

      ssh = {
        dir = ".ssh";
        identities = {
          # Replace with a dedicated master key once generated (currently using water's key)
          master = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICvtEiOyxmPTCmfIcz8fO0iBcbIUZw0LLc6ctahhd+UQ osbyrne@water";
        };
        hosts = {
          # Obtain each host's pubkey with `ssh-keyscan -t ed25519 <host>`
          air = "";
          water = "";
        };
      };

      specialArgs = inputs // {
        inherit
          nixConfig
          nixpkgs-chosen
          username
          dotfilesDirectory
          ssh
          ;
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.treefmt-nix.flakeModule
        inputs.git-hooks.flakeModule
        inputs.agenix-rekey.flakeModule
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
          _module.args.pkgs = inputs'.nixpkgs-unstable.legacyPackages;

          treefmt.programs = {
            nixfmt.enable = true;
            deadnix.enable = true;
            statix.enable = true;
          };

          pre-commit.settings.hooks.treefmt.enable = true;

          packages = {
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
            packages = [
              config.agenix-rekey.package
            ]
            ++ (with pkgs; [
              rage
              ragenix
              age
              ssh-to-age
              nh
              nixfmt
              deadnix
              statix
              nil
              nixd
            ]);
            shellHook = ''
              ${config.pre-commit.shellHook}
            '';
          };
        };

      flake = {
        darwinConfigurations.water = inputs.nix-darwin.lib.darwinSystem {
          inherit specialArgs;
          modules = [
            inputs.determinate.darwinModules.default
            inputs.ragenix.darwinModules.default
            inputs.agenix-rekey.darwinModules.default
            inputs.home-manager.darwinModules.home-manager
            "${inputs.nix-darwin-pr1953}/modules/services/rayfish.nix"

            ./nix/modules/common/base.nix
            ./nix/modules/common/home-manager.nix
            ./nix/modules/darwin/base.nix
            ./nix/hosts/water/configuration.nix
          ];
        };

        nixosConfigurations.air = nixpkgs-chosen.lib.nixosSystem {
          inherit specialArgs;
          modules = [
            inputs.determinate.nixosModules.default
            inputs.disko.nixosModules.disko
            inputs.ragenix.nixosModules.default
            inputs.agenix-rekey.nixosModules.default
            inputs.home-manager.nixosModules.home-manager
            inputs.nixos-hardware.nixosModules.apple-macbook-air-7
            inputs.hermes-agent.nixosModules.default
            "${inputs.nixpkgs-pr601808}/nixos/modules/services/networking/rayfish.nix"

            ./nix/modules/common/base.nix
            ./nix/modules/common/home-manager.nix
            ./nix/modules/nixos/base.nix
            ./nix/modules/nixos/headless-dev.nix
            ./nix/modules/nixos/hermes.nix

            ./nix/hosts/air/disko.nix
            ./nix/hosts/air/hardware-configuration.nix
            ./nix/hosts/air/configuration.nix
          ];
        };
      };
    };
}
