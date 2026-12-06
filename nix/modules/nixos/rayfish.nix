{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.rayfish;
in
{
  options.services.rayfish = {
    enable = lib.mkEnableOption "Rayfish P2P mesh VPN daemon";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.rayfish;
      description = "The Rayfish package to install and run.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.services.rayfish = {
      description = "Rayfish P2P mesh VPN daemon";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "simple";
        ExecStart = "${lib.getExe cfg.package} daemon";
        ExecStopPost = "-${lib.getExe cfg.package} daemon --cleanup";
        Restart = "on-failure";
        RestartSec = "3s";
        LimitNOFILE = 65536;
      };
    };
  };
}
