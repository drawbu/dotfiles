{
  config,
  finputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    finputs.opnix.homeManagerModules.default
    ./browsers
    ./desktop.nix
    ./dev
    ./fonts.nix
    ./obsidian.nix
    ./profiles.nix
    ./wallpapers
    ./yank.nix
    ./paper.nix
  ];

  programs.home-manager.enable = true;

  programs.onepassword-secrets = {
    enable = true;
    tokenFile = "${config.xdg.configHome}/opnix/token";
  };

  programs.nh = {
    enable = true;
    clean = {
      enable = lib.mkDefault true;
      dates = "weekly";
      extraArgs = lib.mkDefault "--keep-since 7d";
    };
    flake = lib.mkDefault "${config.home.homeDirectory}/Developer/dotfiles";
  };

  home = {
    username = "clement";
    homeDirectory =
      if pkgs.stdenv.hostPlatform.isLinux then
        "/home/${config.home.username}"
      else if pkgs.stdenv.hostPlatform.isDarwin then
        "/Users/${config.home.username}"
      else
        throw "mmmh no home directory";

    sessionVariables = {
      DISABLE_TELEMETRY = "1";
      DO_NOT_TRACK = "1";
    };

    packages = with pkgs; [
      cowsay
      fastfetch
      ookla-speedtest
      wget
      #wl-clipboard-x11
      nurl
      unzip
      unar
      nmap
      croc
      wireguard-tools
      ncdu
      zip
      genact
      dust
      dig
      zmx
    ];
  };

  xdg.configFile."nixpkgs/config.nix".text = "{ allowUnfree = true; allowUnsupportedSystem = true; }";
}
