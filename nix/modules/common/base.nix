{
  pkgs,
  lib,
  self,
  nixpkgs-chosen,
  nixpkgs-unstable,
  nixpkgs-stable,
  ...
}:
let
  channels = {
    unstable = {
      flake = nixpkgs-unstable;
      branch = "nixos-unstable";
    };
    stable = {
      flake = nixpkgs-stable;
      branch = "nixos-26.11";
    };
  };

  extraPkgs = lib.concatMapAttrs (name: channel: {
    "pkgs-${name}" =
      if nixpkgs-chosen == channel.flake then
        pkgs
      else
        import channel.flake {
          inherit (pkgs) config;
          inherit (pkgs.stdenv.hostPlatform) system;
        };
  }) channels;
in
{
  _module.args = extraPkgs // {
    inherit channels;
  };

  nixpkgs = {
    config.allowUnfree = lib.mkDefault true;
    overlays = [ self.overlays.default ];
  };
}
