{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  hermesEnvFile = ../../../secrets/hosts/air/hermes_env.age;
  hasHermesEnv = builtins.pathExists hermesEnvFile;

  hermesSessionTokenFile = ../../../secrets/hosts/air/hermes_session_token.age;
  hasHermesSessionToken = builtins.pathExists hermesSessionTokenFile;
in
{
  services.hermes-agent = {
    enable = true;
    addToSystemPackages = true;
    environmentFiles = [
      (if hasHermesEnv then config.age.secrets.hermes_env.path else "/etc/hermes/env")
    ];

    backend = {
      mode = "dashboard";
      host = "air.osnet.ray";
      port = 9119;
      waitFor = "hostname";
      sessionTokenFile =
        if hasHermesSessionToken then
          config.age.secrets.hermes_session_token.path
        else
          "/etc/hermes/session-token";
    };
  };

  age.secrets =
    lib.optionalAttrs hasHermesEnv {
      hermes_env = {
        rekeyFile = hermesEnvFile;
        owner = "root";
        group = "hermes";
        mode = "0640";
      };
    }
    // lib.optionalAttrs hasHermesSessionToken {
      hermes_session_token = {
        rekeyFile = hermesSessionTokenFile;
        owner = "hermes";
        group = "hermes";
        mode = "0600";
        generator.script = { pkgs, ... }: "${lib.getExe pkgs.openssl} rand -hex 32";
      };
    };

  # Share HERMES_HOME cleanly with interactive CLI/TUI sessions
  users.users.${username}.extraGroups = [ "hermes" ];

  # Fallback until hermes_env.age / hermes_session_token.age are created and rekeyed
  systemd.tmpfiles.rules = lib.mkIf (!hasHermesEnv) [
    "d /etc/hermes 0750 root hermes -"
    "f /etc/hermes/env 0640 root hermes -"
  ];

  systemd.services.hermes-session-token = lib.mkIf (!hasHermesSessionToken) {
    description = "Generate Hermes dashboard session token if missing";
    wantedBy = [ "multi-user.target" ];
    before = [ "hermes-backend.service" ];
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
