{ config, pkgs, ... }:
let
  port = 4400;
  secret = config.services.onepassword-secrets.placeholder;
in
{
  services.onepassword-secrets = {
    secrets = {
      doopAuthSecret.reference = "op://deploy/doop/auth-secret";
      # `k1:<base64 32 bytes>`, encrypts the model credentials users connect
      doopEncryptionKeys.reference = "op://deploy/doop/encryption-keys";
    };
    templates.doopEnv = {
      path = "doop.env";
      content = ''
        BETTER_AUTH_SECRET=${secret.doopAuthSecret}
        SECRETS_ENCRYPTION_KEYS=${secret.doopEncryptionKeys}
      '';
      services = [ "doop" ];
    };
  };

  systemd.services.doop = {
    description = "Doop design canvas";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];

    environment = {
      HOST = "127.0.0.1";
      PORT = toString port;
      BETTER_AUTH_URL = "https://design.drawbu.dev";
      AUTH_TRUSTED_PROXIES = "127.0.0.1";
    };

    serviceConfig = {
      ExecStart = "${pkgs.custom.doop}/bin/doop";
      EnvironmentFile = config.services.onepassword-secrets.templatePaths.doopEnv;
      # data/ (PGlite, assets) is resolved from here
      StateDirectory = "doop";
      WorkingDirectory = "/var/lib/doop";
      Restart = "on-failure";
      # above doop's own 15 s flush limit
      TimeoutStopSec = 20;

      DynamicUser = true;
      CapabilityBoundingSet = "";
      NoNewPrivileges = true;
      LockPersonality = true;
      PrivateDevices = true;
      PrivateTmp = true;
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectProc = "invisible";
      ProcSubset = "pid";
      ProtectSystem = "strict";
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
        "AF_NETLINK"
      ];
      # Chromium sandboxes its renderers in user, pid and net namespaces
      RestrictNamespaces = [
        "user"
        "pid"
        "net"
      ];
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      SystemCallArchitectures = "native";
      SystemCallFilter = [
        "@system-service"
        # Chromium's renderer sandbox: memory protection keys, and a chroot
        # inside its own user namespace
        "@pkey"
        "chroot"
        "mincore" # Chromium's memory instrumentation
      ];
      UMask = "0077";
    };
  };

  services.caddy.virtualHosts."design.drawbu.dev".extraConfig = ''
    reverse_proxy 127.0.0.1:${toString port}
    import cloudflare
  '';
}
