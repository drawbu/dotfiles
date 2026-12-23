{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
    lfs.enable = true;
    signing = lib.mkIf config.mod.onepassword.enable {
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILu5dP9F77dUgxHpu7drGx/cMpYPRXw0SjsTOr3sLPBZ"; # op
      signByDefault = true;
      format = "ssh";
      signer = config.mod.onepassword.signer;
    };
    attributes = [ "* merge=mergiraf" ];
    settings = {
      user = {
        email = "git@drawbu.dev";
        name = "Clément";
      };
      init.defaultBranch = "main";
      push = {
        autoSetupRemote = true;
        followTags = true;
      };
      column.ui = "auto";
      tag.sort = "version:refname";
      branch.sort = "-committerdate";
      help.autocorrect = "prompt";
      fetch = {
        prune = true;
        pruneTags = true;
        all = true;
      };
      transfer.connectivityCheck = "auto";
      commit.verbose = true;
      rerere = {
        enabled = true;
        autoupdate = true;
      };
      rebase = {
        autoStash = true;
        updateRefs = true;
      };
      merge.conflictStyle = "diff3";
      merge.mergiraf = {
        name = "mergiraf";
        driver = "mergiraf merge --git %O %A %B -s %S -x %X -y %Y -p %P -l %L";
      };
      ui.diff-editor = ":builtin";
      diff = {
        algorithm = "histogram";
        mnemonicPrefix = true;
        renames = "true";
      };
      alias.l = "log --oneline --decorate --graph";
    };
    ignores = [
      ".vscode"
      ".idea"
      ".claude"
      ".codex"
      "postgres-language-server.jsonc"
      "__pycache__"
      ".?venv"
      ".DS_Store"
      ".env"
      ".direnv"
      ".envrc"
      ".cache"
      ".bin"
      "compile_commands.json"
      ".jj"
      "node_modules"
      "target"
      "*.out"
      "result"
      "result-*"
      "local"
      "notes.md"
    ];
  };

  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        showNumstatInFilesView = true;
        showDivergenceFromBaseBranch = "arrowAndNumber";
      };
      git = {
        overrideGpg = true;
        disableForcePushing = true;
        mainBranches = [
          "master"
          "main"
          "develop"
        ];
      };
      update.method = "never";
      notARepository = "quit";
    };
  };

  home.packages = with pkgs; [ git-open ];
}
