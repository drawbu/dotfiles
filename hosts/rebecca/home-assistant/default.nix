{ config, ... }:
{
  imports = [
    ./dashboard.nix
    ./font.nix
    ./host.nix
    ./monitoring.nix
    ./notifications.nix
    ./theme.nix
  ];

  services.home-assistant = {
    enable = true;
    extraComponents = [
      "isal"
      "default_config"
      "rest"
      "met"
      "mcp_server"
    ];
    extraPackages =
      p: with p; [
        zlib-ng
        python-otbr-api # thread, pulled in by default_config
      ];
    config = {
      homeassistant = {
        name = "Home";
        unit_system = "metric";
        time_zone = config.time.timeZone;
      };
      isal = { };
      mobile_app = { };
      history = { };
      recorder = { };
      logbook = { };
    };
  };

  services.caddy.virtualHosts."home-assistant.drawbu.dev" = {
    extraConfig = ''
      reverse_proxy 127.0.0.1:8123
      import cloudflare
    '';
  };
}
