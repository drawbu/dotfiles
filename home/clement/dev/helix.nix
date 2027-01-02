{ pkgs, ... }:
{
  programs.helix = {
    enable = true;
    settings = {
      theme = "ayu_dark";
      editor = {
        line-number = "relative";
        cursorline = true;
        rulers = [
          80
          120
        ];

        file-picker.hidden = true;

        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };
      };
    };
  };
}
