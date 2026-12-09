{
  lib,
  pkgs,
  ...
}:
{
  environment.systemPackages = [ pkgs.rayfish ];

  # Split-DNS integration for .ray Magic DNS
  services.resolved.enable = true;

  systemd.services.rayfish = {
    description = "Rayfish P2P mesh VPN daemon";
    after = [
      "network-pre.target"
      "network-online.target"
      "NetworkManager.service"
      "systemd-resolved.service"
    ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    path = with pkgs; [
      iproute2
      iptables
      nftables
      systemd
      coreutils
    ];

    serviceConfig = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.rayfish} daemon";
      ExecStopPost = "-${lib.getExe pkgs.rayfish} daemon --cleanup";
      Restart = "on-failure";
      RestartSec = "5s";
      TimeoutStopSec = 20;
      LimitNOFILE = 65536;
    };
  };
}
