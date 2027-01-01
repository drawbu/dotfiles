{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./boot.nix
    ./kanata.nix
    ./microphone.nix
    ./xdg.nix
    ./xserver.nix
  ];

  config = lib.mkIf config.mod.profiles.desktop.enable {
    console.useXkbConfig = true;

    security.soteria.enable = true;
    # Restarting between sessions registers a stale XDG_SESSION_ID.
    systemd.user.services.polkit-soteria.partOf = [ "graphical-session.target" ];

    hardware.bluetooth.enable = true;

    services = {
      pulseaudio.enable = false;
      upower = {
        enable = true;
        criticalPowerAction = "Hibernate";
        percentageAction = 4;
      };
      # For the file manager
      gvfs.enable = true;
      tumbler.enable = true;
      blueman.enable = true;
      speechd.enable = false;

      blocky = {
        enable = true;
        settings = {
          ports.dns = "127.0.0.1:53";
          upstreams.groups.default = [ "1.1.1.1" ];
          blocking = {
            denylists.ads = [ "${pkgs.stevenblack-blocklist.ads}/hosts" ];
            clientGroupsBlock.default = [ "ads" ];
          };
        };
      };

      # Sounds
      pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber.enable = true;
        raopOpenFirewall = true;
      };

      printing = {
        enable = true;
        drivers = with pkgs; [
          gutenprint
          canon-cups-ufr2
          cups-filters
        ];
      };
      avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      libinput.enable = true;
      flatpak.enable = true;
    };

    programs = {
      solaar.enable = true;
      xwayland.enable = true;
    };

    environment = {
      shells = with pkgs; [ zsh ];
      systemPackages = with pkgs; [
        modemmanager
        networkmanagerapplet
      ];
    };

    # virtualisation.waydroid.enable = true;

    system.activationScripts.diff = ''
      if [[ -e /run/current-system ]]; then
        ${pkgs.nix}/bin/nix store diff-closures /run/current-system "$systemConfig"
      fi
    '';

    services.logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";

    fonts.enableDefaultPackages = true;

    programs._1password.enable = true;
    programs._1password-gui = {
      enable = true;
      polkitPolicyOwners = [ "clement" ];
    };
    environment.etc = {
      "1password/custom_allowed_browsers" = {
        text = ''
          .helium-wrapped
        '';
        mode = "0755";
      };
    };
    environment.sessionVariables = {
      OP_BIOMETRIC_UNLOCK_ENABLED = "true";
      NIXOS_OZONE_WL = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "wayland";
      XCURSOR_SIZE = 16;
    };

    networking = {
      timeServers = [
        "0.fr.pool.ntp.org"
        "1.fr.pool.ntp.org"
        "2.fr.pool.ntp.org"
        "3.fr.pool.ntp.org"
      ];
    };

    services.xserver.xkb.extraLayouts.us_qwerty-fr = {
      description = pkgs.qwerty-fr.meta.description;
      languages = [
        "eng"
        "fra"
      ];
      symbolsFile = "${pkgs.qwerty-fr}/share/X11/xkb/symbols/us_qwerty-fr";
    };

    networking.nameservers = [ "127.0.0.1" ];

    # Without a managed slice oomd runs but supervises nothing.
    systemd.oomd = {
      enableRootSlice = true;
      enableUserSlices = true;
      settings.OOM = {
        DefaultMemoryPressureDurationSec = "10s";
      };
    };
  };
}
