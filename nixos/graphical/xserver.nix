{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.mod.profiles.desktop.enable {
    services.xserver = {
      enable = false;
      xkb.layout = lib.mkDefault "us_qwerty-fr";
    };

    services.greetd.enable = true;
    services.displayManager.regreet.enable = true;

    services.displayManager.gdm.enable = false;

    programs.niri = {
      enable = true;
      package = pkgs.unstable.niri;
    };

    # NixOS otherwise injects a stripped PATH via Environment= on the niri.service
    # unit which shadows the imported user-manager PATH. Disabling the default
    # lets niri inherit the full PATH set up by niri-session.
    systemd.user.services.niri.enableDefaultPath = false;
  };
}
