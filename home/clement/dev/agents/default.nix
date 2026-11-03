{
  config,
  lib,
  pkgs,
  ...
}:
let
  skills = {
    riven-triage = ./skills/riven-triage;
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    blood = "${pkgs.custom.blood}/share/skills/blood/skill";
  };
in
{
  imports = [
    ./claude.nix
    ./mcp.nix
    ./opencode.nix
  ];

  programs.claude-code.skills = skills;
  programs.opencode.skills = skills;

  programs.jujutsu.settings."--scope" = [
    {
      "--when".environments = [ "AGENT" ];
      ui = {
        editor = "true";
        diff-editor = "false";
        merge-editor = "false";
        paginate = "never";
      };
    }
  ];

  home = {
    file = {
      ".config/AGENTS.md".source = ./AGENTS.md;
      ".gemini/GEMINI.md".source = ./AGENTS.md;
      ".codex/AGENTS.md".source = ./AGENTS.md;
      ".config/amp/AGENTS.md".source = ./AGENTS.md;
      ".pi/agent/AGENTS.md".source = ./AGENTS.md;

      ".agents/skills" = {
        source = ./skills;
        recursive = true;
      };
    }
    // lib.mapAttrs' (
      name: source: lib.nameValuePair ".agents/skills/${name}" { inherit source; }
    ) skills;

    packages =
      with pkgs;
      [
        llm.agent-browser
        extra.depsrc
        (llm.herdr-core.overrideAttrs (prev: {
          patches = (prev.patches or [ ]) ++ [ ./hc-inherit-env.patch ];
        }))

        llm.amp
        llm.pi
      ]
      ++ lib.optionals config.mod.profiles.desktop.enable [
        llm.agent-desktop
        llm.herdr-app
      ];
  };
}
