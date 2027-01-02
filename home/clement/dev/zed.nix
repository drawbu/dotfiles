{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.zed-editor = {
    enable = lib.mkDefault config.mod.profiles.desktop.enable;
    package = pkgs.unstable.zed-editor;
    mutableUserSettings = true;
    mutableUserKeymaps = true;

    extensions = [
      "astro"
      "dockerfile"
      "git-firefly"
      "html"
      "kdl"
      "latex"
      "lua"
      "lucide-icons"
      "make"
      "neocmake"
      "nix"
      "oxc"
      "phosphor-icons-theme"
      "postgres-language-server"
      "prisma"
      "scss"
      "svelte"
      "templ"
      "toml"
      "typst"
      "vue"
      "zig"
    ];

    userSettings = {
      auto_update = false;
      disable_ai = true;
      telemetry.diagnostics = false;

      vim_mode = true;
      confirm_quit = true;
      autosave = "on_focus_change";
      cli_default_open_behavior = "existing_window";
      diff_view_style = "unified";

      theme = {
        mode = "system";
        light = "Ayu Light";
        dark = "Ayu Dark";
      };
      icon_theme = {
        mode = "system";
        light = "Lucide Light";
        dark = "Phosphor Icons Theme";
      };
      ui_font_family = "Ioskeley Mono";
      ui_font_size = 16;
      buffer_font_family = "Ioskeley Mono";
      buffer_font_size = 16;

      preferred_line_length = 80;
      soft_wrap = "editor_width";
      allow_rewrap = "in_selections";
      wrap_guides = [
        80
        120
      ];

      project_panel.dock = "left";
      outline_panel.dock = "left";
      collaboration_panel.dock = "left";
      git_panel.dock = "left";
      tabs.git_status = true;
      sticky_scroll.enabled = true;
      autoscroll_on_clicks = true;
      diagnostics.inline.enabled = true;
      calls.mute_on_join = true;
      git = {
        blame.show_avatar = true;
        # inline_blame.show_commit_summary = true;
      };

      edit_predictions = {
        mode = "subtle";
        enabled_in_text_threads = false;
      };

      languages = {
        Nix.language_servers = [
          "nixd"
          "!nil"
        ];
        # basedpyright is too based for me
        Python.language_servers = [
          "ty"
          "!basedpyright"
          "!pyright"
        ];
        Zig.show_edit_predictions = false;
        Typst.allow_rewrap = "anywhere";
        LaTeX.allow_rewrap = "anywhere";
      };

      lsp = {
        vtsls = {
          enable_lsp_tasks = true;
          settings = {
            typescript.updateImportsOnFileMove.enabled = "always";
            javascript.updateImportsOnFileMove.enabled = "always";
          };
        };
        rust-analyzer.initialization_options.cargo.targetDir = true;
      };
    };

    userKeymaps =
      let
        esc = builtins.fromJSON "\"\\u001b\"";
      in
      [
        {
          context = "Terminal";
          bindings."shift-enter" = [
            "terminal::SendText"
            "${esc}\r"
          ];
        }
      ];
  };

  xdg.dataFile."zed/extensions/installed/postgres" = lib.mkIf config.programs.zed-editor.enable {
    source = pkgs.custom.zed-postgres;
  };
}
