{
  config,
  lib,
  pkgs,
  ...
}:
{
  home-manager.users.clement = {
    imports = [ ../../home/clement ];
    mod.profiles.desktop.enable = config.mod.profiles.desktop.enable;
    mod.profiles.gaming.enable = config.mod.profiles.gaming.enable;
  };

  users.users.clement = {
    isNormalUser = true;
    initialPassword = "hello";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
    ]
    ++ lib.optionals config.mod.profiles.desktop.enable [
      "libvirtd"

      # ↓ vicinae snippets
      "input"
      "uinput"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILu5dP9F77dUgxHpu7drGx/cMpYPRXw0SjsTOr3sLPBZ" # 1password
      "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIHm0udbjVeJed9Bll/gVvOaiHTQdwAp63sbolXXJSLTMAAAABHNzaDo=" # yubikey
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMMrOn2wbYSXRjc3P1PWK6XZT8rK1mvILZIhjz8HS+oY herdr-mobile" # herdr iphone
    ];
    createHome = true;
  };
}
