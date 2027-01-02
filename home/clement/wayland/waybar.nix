{ pkgs, ... }:
let
  colors = import ../palette.nix;
in
{
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        exclusive = true;
        passthrough = false;
        fixed-center = true;
        ipc = true;
        margin-top = 3;
        margin-left = 4;
        margin-right = 4;

        modules-left = [
          "niri/workspaces"
          "power-profiles-daemon"
          "cpu"
          "temperature"
          "memory"
        ];

        modules-center = [
          "custom/dark-switch"
          "clock"
          "custom/notification"
        ];

        modules-right = [
          "privacy"
          "idle_inhibitor"
          "tray"
          "bluetooth"
          "pulseaudio"
          "battery"
        ];

        battery = {
          interval = 60;
          align = 0;
          rotate = 0;
          full-at = 100;
          design-capacity = false;
          states = {
            good = 95;
            warning = 30;
            critical = 20;
          };
          format = "<big>{icon}</big>  {capacity}%";
          format-charging = " {capacity}%";
          format-plugged = " {capacity}%";
          format-full = "{icon} Full";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
          format-time = "{H}h {M}min";
          tooltip = true;
          tooltip-format = "{timeTo}";
        };

        bluetooth = {
          format = "";
          format-connected = " {num_connections}";
          tooltip-format = " {device_alias}";
          tooltip-format-connected = "{device_enumerate}";
          tooltip-format-enumerate-connected = "Name: {device_alias}\nBattery: {device_battery_percentage}%";
          on-click = "blueman-manager";
        };

        clock = {
          format = "{:%b %d %H:%M}";
          format-alt = " {:%H:%M   %Y, %d %B, %A}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span color='#${colors.orange}'><b>{}</b></span>";
              days = "<span color='#${colors.fg}'><b>{}</b></span>";
              weeks = "<span color='#${colors.muted}'><b>W{}</b></span>";
              weekdays = "<span color='#${colors.blue}'><b>{}</b></span>";
              today = "<span color='#${colors.red}'><b><u>{}</u></b></span>";
            };
          };
        };

        cpu = {
          format = "󰍛 {usage}%";
          interval = 5;
        };

        "niri/workspaces" = {
          hide-empty = true;
        };

        memory = {
          interval = 10;
          format = "󰾆 {used:0.1f}G";
          tooltip = true;
          tooltip-format = "{used:0.1f}GB/{total:0.1f}G";
          on-click = "ghostty --title=btop -e btop";
        };

        privacy = {
          icon-size = 14;
          modules = [
            {
              type = "screenshare";
              tooltip = true;
            }
          ];
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "";
          format-icons = {
            default = [
              ""
              ""
              " "
            ];
          };
          on-click = "pavucontrol";
          on-scroll-up = "pamixer -i 5";
          on-scroll-down = "pamixer -d 5";
          scroll-step = 5;
          on-click-right = "pamixer -t";
          smooth-scrolling-threshold = 1;
          ignored-sinks = [ "Easy Effects Sink" ];
        };

        temperature = {
          interval = 10;
          tooltip = false;
          critical-threshold = 82;
          format-critical = "{icon} {temperatureC}°C";
          format = "󰈸 {temperatureC}°C";
          hwmon-path-abs = "/sys/devices/pci0000:00/0000:00:18.3/hwmon";
          input-filename = "temp1_input";
        };

        tray = {
          spacing = 20;
        };

        idle_inhibitor = {
          format = "{icon}";
          format-icons = {
            activated = "󰅶";
            deactivated = "󰛊";
          };
          tooltip-format-activated = "Caffeine active";
          tooltip-format-deactivated = "Caffeine unactive";
        };

        power-profiles-daemon = {
          format = "{icon}";
          tooltip-format = "Power profile: {profile}\nDriver: {driver}";
          tooltip = true;
          format-icons = {
            default = "";
            performance = "";
            balanced = "";
            power-saver = "";
          };
        };

        "custom/notification" = {
          tooltip = false;
          format = "{icon}";
          format-icons = {
            notification = "<span foreground='red'><sup></sup></span>";
            none = "";
            dnd-notification = "<span foreground='red'><sup></sup></span>";
            dnd-none = "";
            inhibited-notification = "<span foreground='red'><sup></sup></span>";
            inhibited-none = "";
            dnd-inhibited-notification = "<span foreground='red'><sup></sup></span>";
            dnd-inhibited-none = "";
          };
          return-type = "json";
          exec-if = "which swaync-client";
          exec = "swaync-client -swb";
          on-click = "swaync-client -t -sw";
          on-click-right = "swaync-client -d -sw";
          escape = true;
        };

        "custom/dark-switch" = {
          format = "󱎖 ";
          on-click = "dark";
          tooltip = "Dark mode";
        };
      };
    };
    style = ''
      * {
        font-family: "Ioskeley Mono", "Symbols Nerd Font";
        font-weight: bold;
        min-height: 0;
        font-size: 100%;
        padding: 0px;
        margin-top: 1px;
        margin-bottom: 1px;
      }

      window#waybar {
        background: rgba(0, 0, 0, 0);
      }

      window#waybar.hidden {
        opacity: 0.5;
      }

      tooltip {
        background: #${colors.bg};
        border-radius: 8px;
      }

      tooltip label {
        color: #${colors.fg};
        margin-right: 5px;
        margin-left: 5px;
      }

      .modules-right,
      .modules-center,
      .modules-left {
        background-color: rgba(0, 0, 0, 0.6);
        border: none;
        border-radius: 8px;
      }

      #workspaces button {
        padding: 2px;
        color: #${colors.muted};
        margin-right: 5px;
      }

      #workspaces button.active {
        color: #${colors.fg};
        border-radius: 3px 3px 3px 3px;
      }

      #workspaces button.focused {
        color: #${colors.fg};
      }

      #workspaces button.urgent {
        color: #${colors.red};
        border-radius: 8px;
      }

      #workspaces button:hover {
        color: #${colors.fg};
        border-radius: 3px;
      }

      #battery,
      #bluetooth,
      #clock,
      #cpu,
      #custom-notification,
      #language,
      #memory,
      #privacy,
      #pulseaudio,
      #temperature,
      #tray,
      #workspaces,
      #idle_inhibitor,
      #power-profiles-daemon,
      #custom-dark-switch {
        color: #${colors.fg};
        padding: 0px 10px;
        border-radius: 8px;
      }

      #temperature.critical {
        background-color: #${colors.alert};
      }

      @keyframes blink {
        to {
          color: #000000;
        }
      }

      #taskbar button.active {
        background-color: #${colors.muted};
      }

      #battery.critical:not(.charging) {
        color: #${colors.alert};
        animation-name: blink;
        animation-duration: 0.5s;
        animation-timing-function: linear;
        animation-iteration-count: infinite;
        animation-direction: alternate;
      }

      #privacy {
        color: #${colors.orange};
      }
    '';
  };
}
