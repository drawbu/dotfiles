{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./agents
    ./btop.nix
    ./distrobox.nix
    ./editorconfig.nix
    ./gh.nix
    ./ghostty.nix
    ./git.nix
    ./helix.nix
    ./jujutsu.nix
    ./shell
    ./vim
    ./zed.nix
  ];

  manual = {
    manpages.enable = true;
    html.enable = true;
  };

  programs = {
    man.enable = true;
    vscode = {
      enable = lib.mkDefault config.mod.profiles.desktop.enable;
      package = pkgs.unstable.vscode;
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    cargo = {
      enable = true;
      package = null; # cargo is provided by rustup, not Nix
      settings = {
        build.rustc-wrapper = lib.getExe pkgs.sccache;
        net.git-fetch-with-cli = true;
      };
    };

    zellij = {
      enable = true;
      settings = {
        theme_dark = "catppuccin-mocha";
        theme_light = "catppuccin-latte";
        show_startup_tips = false;
      };
    };
  };

  home = {
    file = {
      ".clang-tidy".source = ./.clang-tidy;
      ".clang-format".source = ./.clang-format;
      ".clangd".source = ./.clangd;
      ".npmrc".text = ''
        update-notifier = false
      '';
    };

    sessionPath = [
      "$NPM_PREFIX/bin"
      "$PNPM_HOME"
      "${config.home.homeDirectory}/.local/bin"
      "$ANDROID_HOME/platform-tools"
    ];

    sessionVariables = {
      # Rust
      CARGO_HOME = "${config.home.homeDirectory}/.cargo";
      RUSTUP_HOME = "${config.home.homeDirectory}/.rustup";
      NPM_PREFIX = "${config.home.homeDirectory}/.npm";
      PNPM_HOME = "${config.home.homeDirectory}/.pnpm";
      NODE_OPTIONS = "--max-old-space-size=8192";
      ANDROID_HOME = "${config.home.homeDirectory}/.local/share/Android/Sdk";
    };

    packages =
      with pkgs;
      [
        # tools
        gcc16
        (lib.hiPrio llvmPackages_latest.clang) # note: cc from clang & gcc collides
        libcxx
        (python314.withPackages (
          ps: with ps; [
            requests
            pytest
            pillow
          ]
        ))
        rustup
        go
        cargo-mommy
        cargo-nextest
        cargo-watch
        cargo-audit
        nodejs_latest
        corepack
        deno
        typescript
        opentofu
        terraform
        lua

        # cool man pages
        man-pages
        man-pages-posix
        stdman

        # random tools
        hyperfine
        tldr
        file
        ripgrep
        fd
        sd
        jq
        yq-go
        bear
        nixpkgs-review
        entr
        ffmpeg
        cmake
        gnumake
        nixfmt
        alejandra
        pkg-config
        just
        kubectl
        glab
        whois
        tokei
        nix-output-monitor
        lucky-commit
        postgresql_19
        uiua
        jless
        hydra-check
        patchutils
        poppler-utils
        sccache

        # language servers
        lua-language-server
        nixd
        clang-analyzer
        llvmPackages_latest.clang-tools
        llvmPackages_latest.lldb
        pyright
        vscode-langservers-extracted
        emmet-language-server
        tailwindcss-language-server
        typescript-language-server
        svelte-language-server
        bash-language-server
        shellcheck
        shfmt
        gdtoolkit_4
        asm-lsp
        dockerfile-language-server
        docker-compose-language-service
        gopls
        cmake-language-server
        templ
        htmx-lsp
        terraform-ls
        yaml-language-server
        typos-lsp
        harper
        postgres-language-server

        typst
        asciinema
        asciinema-agg
        act
        dive
        yubikey-manager
        temurin-bin-21
        (maven.override { jdk_headless = temurin-bin-21; })
        difftastic
        mergiraf
        uv
        ruff
        ty
        cloudflared
        unstable.wrangler
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        # linux-manual
        valgrind
        gdb
        custom.blood
      ];
  };
}
