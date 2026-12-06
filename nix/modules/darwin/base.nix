{
  lib,
  channels,
  nixpkgs-chosen,
  nixConfig,
  username,
  ...
}:
{
  determinateNix = {
    enable = true;

    # Registry entries written to /etc/nix/registry.json for Determinate Nix on macOS
    registry = {
      nixpkgs = {
        exact = true;
        from = {
          type = "indirect";
          id = "nixpkgs";
        };
        to = {
          type = "path";
          path = "${nixpkgs-chosen}";
        };
      };
    }
    // lib.concatMapAttrs (name: channel: {
      "nixpkgs-${name}" = {
        exact = true;
        from = {
          type = "indirect";
          id = "nixpkgs-${name}";
        };
        to = {
          type = "path";
          path = "${channel.flake}";
        };
      };
    }) channels;

    # Custom settings managed via /etc/nix/nix.custom.conf
    customSettings = nixConfig // {
      auto-optimise-store = lib.mkDefault true;
      builders-use-substitutes = lib.mkDefault true;
      use-xdg-base-directories = lib.mkDefault true;
      extra-trusted-users = [ "@admin" ];

      # Reactive on-demand GC when disk space gets low
      min-free = lib.mkDefault (10 * 1024 * 1024 * 1024); # 10 GiB
      max-free = lib.mkDefault (25 * 1024 * 1024 * 1024); # 25 GiB
    };
  };

  sops.age.keyFile = lib.mkDefault "/Users/${username}/.config/sops/age/keys.txt";
}
