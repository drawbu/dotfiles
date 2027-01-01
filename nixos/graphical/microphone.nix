{ config, lib, ... }:
{
  config = lib.mkIf config.mod.profiles.desktop.enable {
    services.pipewire.extraConfig.pipewire."90-yeti-eq"."context.modules" = [
      {
        name = "libpipewire-module-filter-chain";
        args = {
          "node.description" = "Yeti EQ";
          "filter.graph" = {
            nodes = [
              {
                type = "builtin";
                name = "rumble";
                label = "bq_highpass";
                control = {
                  Freq = 80.0;
                  Q = 0.707;
                };
              }
              {
                type = "builtin";
                name = "boom";
                label = "bq_lowshelf";
                control = {
                  Freq = 200.0;
                  Q = 0.707;
                  Gain = -4.0;
                };
              }
              {
                type = "builtin";
                name = "clarity";
                label = "bq_highshelf";
                control = {
                  Freq = 3500.0;
                  Q = 0.707;
                  Gain = 5.0;
                };
              }
            ];
            links = [
              {
                output = "rumble:Out";
                input = "boom:In";
              }
              {
                output = "boom:Out";
                input = "clarity:In";
              }
            ];
          };
          "audio.position" = [ "MONO" ];
          "capture.props" = {
            "node.name" = "yeti-eq.input";
            "node.passive" = true;
          };
          "playback.props" = {
            "node.name" = "yeti-eq";
            "media.class" = "Audio/Source";
            "filter.smart" = true;
            "filter.smart.name" = "yeti-eq";
            "filter.smart.target" = {
              "node.nick" = "Yeti Stereo Microphone";
              "media.class" = "Audio/Source";
            };
          };
        };
      }
    ];
  };
}
