{
  config,
  lib,
  pkgs,
  ...
}:
let
  minegrub = pkgs.fetchFromGitHub {
    owner = "Lxtharia";
    repo = "minegrub-world-sel-theme";
    rev = "02c155c446852325f0f6014d7c99eb807c35e13c";
    hash = "sha256-+K6RMInKtRBsjiBYqHNAq2vxj3jTZB5dtdaGPady9iI=";
  };
in
{
  config = lib.mkIf config.mod.profiles.desktop.enable {
    systemd.settings.Manager.DefaultEnvironment = "OS_PROBER_DISABLE_DEBUG=1";

    boot.loader = {
      efi.canTouchEfiVariables = true;
      grub = {
        enable = true;
        efiSupport = true;
        device = "nodev";
        gfxmodeEfi = "1920x1080x32";
        theme = "${minegrub}/minegrub-world-selection";
      };
    };

    services.bootvine.enable = true;
  };
}
