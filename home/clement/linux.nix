{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
{
  imports = [
    ./gaming.nix
    ./soloist.nix
    ./wayland
  ];

  home = {
    sessionVariables.DOCKER_HOST = "unix:///run/user/1000/podman/podman.sock";
    packages = with pkgs; [
      door-knocker
      ventoy-full
      xsel
      libnotify
      wl-clipboard
      yubioath-flutter
      pods
      feh
      obs-studio
      gnome-font-viewer
      file-roller
      nautilus
      # segfaults otherwise https://github.com/NixOS/nixpkgs/pull/557126
      # (unstable.orca-slicer.overrideAttrs (old: {
      #   buildInputs = lib.remove pkgs.unstable.gcc-unwrapped old.buildInputs;
      # }))
      (bambu-studio.override {
        withNvidiaGLWorkaround = lib.elem "nvidia" osConfig.services.xserver.videoDrivers;
      })
      appimage-run
      pavucontrol
      pwvucontrol
      warp
      resources
      filezilla
      figma-agent
      gnome-disk-utility
      rpi-imager
      gcr_3
      loupe
      freecad
      cine
      vinegar
      custom.paper-desktop

      librepods
      awww
      playerctl
    ];
  };

  xdg = {
    configFile."vinegar/config.toml".source = (pkgs.formats.toml { }).generate "vinegar.toml" {
      studio = {
        env.DISPLAY = "";
        renderer = "D3D11";
      };
    };
    systemDirs.data = [
      "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
      "/var/lib/flatpak/exports/share"
    ];
    autostart = {
      enable = true;
      readOnly = true;
      entries =
        let
          onepassword-silent = pkgs.runCommand "1password-silent-autostart" { } ''
            mkdir -p $out/share/applications
            sed 's|^Exec=1password |Exec=1password --silent |' \
              ${osConfig.programs._1password-gui.package}/share/applications/com.onepassword.OnePassword.desktop \
              > $out/share/applications/1password.desktop
          '';
        in
        [ "${onepassword-silent}/share/applications/1password.desktop" ];
    };
  };

  services = {
    gpg-agent = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
      enableSshSupport = true;
    };

    blueman-applet.enable = true;
    swaync.enable = true;
    gnome-keyring.enable = true;
    swayosd.enable = true;
  };

  programs = {
    vicinae = {
      enable = true;
      systemd.enable = true;
      mutableSettings = true;
      settings.theme = {
        dark.name = "vicinae-dark";
        light.name = "vicinae-light";
      };
    };
    swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;
    };
  };
}
