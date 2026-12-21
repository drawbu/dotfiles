{
  config,
  finputs,
  lib,
  ...
}:
let
  inherit (finputs) self;
in
{
  nix = {
    gc.automatic = false;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-community.cachix.org"
        "https://cache.numtide.com?priority=42"
        "https://cache.drawbu.dev"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "cache.drawbu.dev-1:8E4dAiWUSwTDkBhkF1kNz9p2hTqlBb7UsbeO29oKPlw="
      ];
      connect-timeout = 5;
      keep-outputs = true;
      keep-derivations = true;
      warn-dirty = false;
    };
    optimise.automatic = true;

    # TODO
    # channel.enable = false;

    registry = {
      nixpkgs.flake = finputs.nixpkgs;
      unstable.flake = finputs.nixpkgs_unstable;
      llm.flake = finputs.llm-agents;
    };

    nixPath = [
      "nixpkgs=${finputs.nixpkgs}"
      "unstable=${finputs.nixpkgs_unstable}"
    ];
  };

  # Add src/ to $out
  system.systemBuilderCommands = "ln -s ${self.sourceInfo.outPath} $out/src";
  # Add git version to nixos label
  system.nixos.label = lib.concatStringsSep "-" (
    (lib.sort (x: y: x < y) config.system.nixos.tags)
    ++ [ "${config.system.nixos.version}.${self.sourceInfo.shortRev or "dirty"}" ]
  );
}
