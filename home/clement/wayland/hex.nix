{ finputs, pkgs, ... }:
{
  imports = [ finputs.hex.homeManagerModules.default ];

  programs.hex = {
    enable = true;
    package = finputs.hex.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (prev: {
      # Hex refuses to read the focused window on niri, which supports it since 26.12.
      patches = (prev.patches or [ ]) ++ [ ./hex-niri.patch ];
    });
    autostart = true;

    # Only Whisper and Qwen3-ASR take the screen text into account.
    model = "qwen3_asr06_b";
    language = "auto";
    installModel = true;

    settings = {
      "labs.local_ocr" = true;
      "labs.only_my_languages" = true;
      "labs.auto_languages" = [
        "en"
        "fr"
      ];
      "labs.live_typing" = true; # Falls back to pasting.
      "transcription.recognition_hints" =
        "NixOS, niri, jujutsu, jj, nixpkgs, PR, Reflog, herdr, Doop, gix";
    };
  };
}
