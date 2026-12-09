{
  pkgs,
  username,
  ...
}:
{
  services.hermes-agent = {
    enable = true;
    addToSystemPackages = true;
    environmentFiles = [ "/etc/hermes/env" ];

    backend = {
      mode = "dashboard";
      host = "air.osnet.ray";
      port = 9119;
      waitFor = "hostname";
      sessionTokenFile = "/etc/hermes/session-token";
    };
  };

  # Share HERMES_HOME cleanly with interactive CLI/TUI sessions
  users.users.${username}.extraGroups = [ "hermes" ];

  # Ensure runtime secret directory and env file exist (never committed to Git)
  systemd.tmpfiles.rules = [
    "d /etc/hermes 0750 root hermes -"
    "f /etc/hermes/env 0640 root hermes -"
  ];

  # Auto-generate a dashboard session token on first boot if missing
  systemd.services.hermes-session-token = {
    description = "Generate Hermes dashboard session token if missing";
    wantedBy = [ "multi-user.target" ];
    before = [ "hermes-agent-backend.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      mkdir -p /etc/hermes
      chown root:hermes /etc/hermes
      chmod 0750 /etc/hermes
      if [ ! -s /etc/hermes/session-token ]; then
        ${pkgs.openssl}/bin/openssl rand -hex 32 > /etc/hermes/session-token
      fi
      chown hermes:hermes /etc/hermes/session-token
      chmod 0600 /etc/hermes/session-token
    '';
  };
}
