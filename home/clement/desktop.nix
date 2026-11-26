{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.zathura = {
    enable = lib.mkDefault config.mod.profiles.desktop.enable;
    options.selection-clipboard = "clipboard";
  };

  home.packages = lib.optionals config.mod.profiles.desktop.enable (
    with pkgs;
    [
      chiri
      discord
      (if stdenv.hostPlatform.isDarwin then libreoffice-bin else libreoffice-qt)
      libresprite
      spotify
      teams-for-linux
      thunderbird
      (if stdenv.hostPlatform.isDarwin then vlc-bin else vlc)
    ]
  );
}
