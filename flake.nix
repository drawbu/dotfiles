{
  inputs = {
    systems.url = "github:nix-systems/default";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs_unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs_previous.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.inputs.flake-compat.follows = "nix-alien/flake-compat";

    nix-alien.url = "github:thiagokokada/nix-alien";
    nix-alien.inputs.nixpkgs.follows = "nixpkgs";

    hyprqtile.url = "github:drawbu/hyprqtile";
    hyprqtile.inputs.nixpkgs.follows = "nixpkgs";

    jj.url = "github:jj-vcs/jj/v0.48.0";
    jj.inputs.nixpkgs.follows = "nixpkgs";
    jj.inputs.flake-utils.inputs.systems.follows = "systems";
    jj.inputs.rust-overlay.follows = "jj-mesh/rust-overlay";

    jj-mesh.url = "github:baptiste0928/jj-mesh/v0.3.2";
    jj-mesh.inputs.nixpkgs.follows = "nixpkgs";
    jj-mesh.inputs.jujutsu.follows = "jj";

    opnix.url = "github:brizzbuzz/opnix/v0.13.0";
    opnix.inputs.nixpkgs.follows = "nixpkgs";
    opnix.inputs.flake-utils.follows = "jj/flake-utils";

    yank.url = "git+https://tangled.org/drawbu.dev/yank?ref=refs/tags/v0.1.1";
    yank.inputs.nixpkgs.follows = "nixpkgs_unstable";

    llm-agents.url = "github:numtide/llm-agents.nix";
    llm-agents.inputs.nixpkgs.follows = "nixpkgs_unstable";
    llm-agents.inputs.flake-parts.follows = "yank/flake-parts";
    llm-agents.inputs.systems.follows = "systems";

    depsrc.url = "github:baptiste0928/depsrc/v0.1.2";
    depsrc.inputs.nixpkgs.follows = "nixpkgs_unstable";

    voxtype.url = "github:peteonrails/voxtype/v2.0.0";
    voxtype.inputs.nixpkgs.follows = "nixpkgs_unstable";
    voxtype.inputs.flake-utils.follows = "jj/flake-utils";
  };

  outputs =
    { self, ... }@inputs:
    let
      inherit (inputs.nixpkgs) lib;

      hardware = inputs.nixos-hardware.nixosModules;

      specialArgs' = {
        finputs = inputs;
      };

      mkHome = extraSpecialArgs: {
        home-manager = {
          inherit extraSpecialArgs;
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          verbose = true;
        };
      };

      mkHost =
        {
          modules ? [ ],
          desktop ? false,
          gaming ? false,
        }:
        inputs.nixpkgs.lib.nixosSystem {
          specialArgs = specialArgs';
          modules = [
            ./nixos/nixpkgs.nix
            ./nixos/profiles.nix
            ./nixos/podman.nix
            inputs.home-manager.nixosModules.home-manager
            (mkHome specialArgs')
            {
              mod.profiles.desktop.enable = desktop;
              mod.profiles.gaming.enable = gaming;
            }
            inputs.opnix.nixosModules.default
            (
              { pkgs, ... }:
              {
                environment.systemPackages = [
                  inputs.opnix.packages.${pkgs.stdenv.hostPlatform.system}.default
                ];
              }
            )
          ]
          ++ modules;
        };

      eachSystem = lib.genAttrs (import inputs.systems);
      nixpkgs' = fn: eachSystem (system: fn (import inputs.nixpkgs { inherit system; }));
    in
    {
      formatter = nixpkgs' (pkgs: pkgs.nixfmt-tree);

      hydraJobs = {
        nixos = lib.mapAttrs (name: config: config.config.system.build.toplevel) self.nixosConfigurations;
      };

      homeConfigurations = {
        clement = inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
          extraSpecialArgs = specialArgs';
          modules = [
            ./nixos/nixpkgs.nix
            ./home/clement
            {
              targets.genericLinux.enable = true;
              home.stateVersion = "26.05";
            }
          ];
        };
      };

      darwinConfigurations = {
        kiwi = inputs.nix-darwin.lib.darwinSystem rec {
          specialArgs = specialArgs';
          modules = [
            ./nixos/nixpkgs.nix
            ./hosts/kiwi
            inputs.home-manager.darwinModules.home-manager
            (mkHome specialArgs)
          ];
        };
      };

      nixosConfigurations = {
        "maine" = mkHost {
          desktop = true;
          gaming = true;
          modules = [
            ./hosts/maine
            hardware.common-cpu-intel
            hardware.common-pc
            hardware.common-pc-ssd
          ];
        };

        "lucy" = mkHost {
          desktop = true;
          gaming = true;
          modules = [
            ./hosts/lucy
            hardware.framework-amd-ai-300-series
          ];
        };

        "faraday" = mkHost {
          modules = [
            ./hosts/faraday
            inputs.nixos-wsl.nixosModules.default
          ];
        };

        "rebecca" = mkHost {
          modules = [
            ./hosts/rebecca
            hardware.common-cpu-intel
            hardware.common-pc
            hardware.common-pc-ssd
          ];
        };
      };
    };
}
