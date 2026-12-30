{ finputs, pkgs, ... }:
{
  imports = [ finputs.voxtype.homeManagerModules.default ];

  programs.voxtype = {
    enable = true;
    package = finputs.voxtype.packages.${pkgs.stdenv.hostPlatform.system}.default;
    engine = "parakeet";
    service.enable = true;

    settings = {
      parakeet.model = "parakeet-ultra-Q8_0.gguf";
      output = {
        mode = "type";
        notification.on_transcription = false;
      };
      tray.enabled = false;
      osd = {
        frontend = "quickshell";
        style = "capsule";
      };
      vocabulary.terms = [
        "NixOS"
        "niri"
        "jujutsu"
        "nixpkgs"
      ];
    };
  };

  home.packages = [ pkgs.quickshell ];

  # The module only fetches Whisper models.
  xdg.dataFile."voxtype/models/parakeet-ultra-Q8_0.gguf".source = pkgs.fetchurl {
    url = "https://models.voxtype.io/parakeet/parakeet-ultra-q8_0-a1539be1b849ea7463b88343e5277b373d0c4ea9/parakeet-ultra-Q8_0.gguf";
    hash = "sha256-AHpZdh6SWHefGJ3zlrUNErg7tbeeZt9LlVwjDS8qClk=";
  };

  # The Nix package leaves these out.
  xdg.configFile."voxtype/osd".source = "${finputs.voxtype}/examples/osd-packages";
}
