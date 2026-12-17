{ lib, pkgs, ... }:
let
  work = {
    email = "cboillot@advanced-schema.com";
    signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM0J6XUw6LIBI0TlW++l3oe9sn33DcRpZdrUJ7QPclYw";
  };
in
{
  imports = [
    ../../nixos/base.nix
    ../../nixos/users/clement.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "faraday";
  system.stateVersion = "26.05";

  wsl = {
    enable = true;
    defaultUser = "clement";
    ssh-agent.enable = true;
    startMenuLaunchers = true;
    useWindowsDriver = true;
    extraBin = [
      { src = lib.getExe' pkgs.coreutils "cp"; }
    ];
  };

  virtualisation = {
    docker.enable = true;
    podman.enable = true;
  };

  users.users.clement.extraGroups = [
    "docker"
    "podman"
  ];

  services.tailscale.enable = true;
  services.openssh.enable = true;

  environment.sessionVariables = {
    GALLIUM_DRIVER = "d3d12";
    LD_LIBRARY_PATH = [ "/usr/lib/wsl/lib" ];
  };

  home-manager.users.clement =
    {
      config,
      osConfig,
      pkgs,
      lib,
      ...
    }:
    {
      home.stateVersion = osConfig.system.stateVersion;

      home.packages = with pkgs; [
        (lib.hiPrio nodejs_26)
        # libserdes does not build against glibc 2.44.
        previous.kcat
        previous.dbeaver-bin
        # unstable.bruno
        bruno-cli
        wsl-open
        xdg-utils
      ];

      mod.onepassword = {
        enable = true;
        signer = "op-ssh-sign.exe";
        agent = "\${XDG_RUNTIME_DIR}/wsl2-ssh-agent.sock";
      };

      programs.git.includes = [
        {
          condition = "gitdir:~/work/";
          contents.user = { inherit (work) email signingKey; };
        }
      ];
      programs.git.ignores = [ "application-local.properties" ];

      programs.jujutsu.settings.colors."author ${work.email}" = "yellow";
      programs.jujutsu.settings."--scope" = [
        {
          "--when".repositories = [ "~/work" ];
          user = { inherit (work) email; };
          signing.key = work.signingKey;
          revset-aliases."mine()" = "author_email(exact:'${work.email}')";
        }
      ];

      programs.nh.flake = "${config.home.homeDirectory}/perso/dotfiles";

      programs.zed-editor = {
        enable = true;
        extensions = [
          "angular"
          "java"
        ];
        userSettings = {
          file_types = {
            SQL = [ "*.sql" ];
            "Freemarker SQL" = [ "*.tpl" ];
          };
          lsp = {
            angular.initialization_options = { };
            jdtls.settings.java_home = "${pkgs.jdk25.home}";
          };
        };
      };
      xdg.dataFile."zed/extensions/installed/freemarker-sql".source = pkgs.custom.zed-freemarker-sql;

      programs.zathura.enable = true;
      programs.obsidian = {
        enable = true;
        package = pkgs.obsidian.override { commandLineArgs = "--disable-gpu-rasterization"; };
      };

      xdg.enable = true;
      xdg.desktopEntries.wsl-open = {
        name = "Windows default application";
        exec = "wsl-open %u";
        noDisplay = true;
      };
      xdg.mimeApps = {
        enable = true;
        defaultApplications =
          lib.genAttrs [
            "text/html"
            "x-scheme-handler/http"
            "x-scheme-handler/https"
          ] (_: "wsl-open.desktop")
          // {
            "x-scheme-handler/bruno" = "bruno.desktop";
          };
      };
    };
}
