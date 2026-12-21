{ config, ... }:
let
  bind = "127.0.0.1:5000";
in
{
  services.onepassword-secrets.secrets.harmoniaSigningKey = {
    reference = "op://deploy/harmonia/signing-key";
    services = [ "harmonia" ];
  };

  services.harmonia.cache = {
    enable = true;
    signKeyPaths = [ config.services.onepassword-secrets.secretPaths.harmoniaSigningKey ];
    settings = { inherit bind; };
  };

  services.caddy.virtualHosts."cache.drawbu.dev".extraConfig = ''
    reverse_proxy ${bind}
    import cloudflare
  '';
}
