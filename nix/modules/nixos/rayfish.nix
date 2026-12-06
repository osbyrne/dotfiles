{
  lib,
  pkgs,
  ...
}:
{
  environment.systemPackages = [ pkgs.rayfish ];

  systemd.services.rayfish = {
    description = "Rayfish P2P mesh VPN daemon";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.rayfish} daemon";
      ExecStopPost = "-${lib.getExe pkgs.rayfish} daemon --cleanup";
      Restart = "on-failure";
      RestartSec = "3s";
      LimitNOFILE = 65536;
    };
  };
}
