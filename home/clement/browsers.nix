{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.firefox = {
    enable = lib.mkDefault config.mod.profiles.desktop.enable;
    languagePacks = [
      "en-US"
      "fr-FR"
    ];

    profiles."clement" = {
      settings = {
        "middlemouse.paste" = false;
        "browser.aboutConfig.showWarning" = false;
        "browser.toolbars.bookmarks.visibility" = "always";
      };
    };
  };

  home.packages =
    lib.optionals (config.mod.profiles.desktop.enable && pkgs.stdenv.hostPlatform.isLinux)
      [
        (pkgs.custom.helium-browser.override {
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
}
