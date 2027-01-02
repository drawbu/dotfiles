{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.mod.idle.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Whether the session dims, locks and suspends on its own once idle, and
      locks before suspending. The manual lock keybind works either way.
    '';
  };

  config = {
    services.swayidle = {
      enable = true;
      events = {
        "before-sleep" =
          lib.mkIf config.mod.idle.enable "${lib.getExe' pkgs.systemd "loginctl"} lock-session";
        "lock" = "${lib.getExe config.programs.swaylock.package} -f";
      };
      timeouts = lib.optionals config.mod.idle.enable [
        {
          timeout = 150;
          command = "${lib.getExe pkgs.brightnessctl} -s set 10%";
          resumeCommand = "${lib.getExe pkgs.brightnessctl} -r";
        }
        {
          timeout = 600;
          command = "${lib.getExe' pkgs.systemd "loginctl"} lock-session";
        }
        {
          timeout = 630;
          command = "${lib.getExe' pkgs.systemd "systemctl"} suspend-then-hibernate";
        }
      ];
    };

    programs.swaylock = {
      enable = true;
      package = pkgs.swaylock-effects;
      settings =
        let
          colors = import ../palette.nix;
          each =
            part: color:
            lib.genAttrs (map (state: "${part}${state}-color") [
              ""
              "-clear"
              "-caps-lock"
              "-ver"
              "-wrong"
            ]) (_: color);
        in
        {
          screenshots = true;
          effect-blur = "12x7";

          # Offsets count from the top left and are shared by every output, so
          # only the top edge lines up on all of them.
          indicator-y-position = 48;
          indicator-radius = 14;
          indicator-thickness = 4;
          indicator-caps-lock = true;

          key-hl-color = "ffffff";
          bs-hl-color = colors.orange;
          caps-lock-key-hl-color = "ffffff";
          caps-lock-bs-hl-color = colors.orange;
          separator-color = "00000000";
        }
        // each "inside" "00000000"
        // each "line" "00000000"
        // each "text" "00000000" # illegible at this size
        // {
          ring-color = "ffffff40";
          ring-clear-color = "ffffff40";
          ring-caps-lock-color = colors.yellow;
          ring-ver-color = colors.blue;
          ring-wrong-color = colors.red;
        };
    };

  };
}
