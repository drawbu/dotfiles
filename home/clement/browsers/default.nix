{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./firefox.nix
  ];

  config = lib.mkIf (config.mod.profiles.desktop.enable && pkgs.stdenv.hostPlatform.isLinux) {
    home.packages = with pkgs; [
      (callPackage ./helium.nix {
        initialPreferences = {
          helium.browser = {
            layout = 2;
            centered_location_bar = true;
            rounded_frame = true;
          };
          bookmark_bar.show_on_all_tabs = true;
        };
      })
    ];
  };
}
