{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.mod = {
    profiles = {
      desktop.enable = lib.mkEnableOption "desktop workstation profile" // {
        default = pkgs.stdenv.hostPlatform.isDarwin;
      };
      gaming.enable = lib.mkEnableOption "gaming profile";
    };

    onepassword = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = config.mod.profiles.desktop.enable;
        description = ''
          Whether the 1Password app runs on this host. It provides the ssh agent
          used to authenticate, and `op-ssh-sign` used to sign commits. Hosts
          without it fall back to whatever agent the environment provides (a
          forwarded one, typically) and do not sign.
        '';
      };

      signer = lib.mkOption {
        type = lib.types.str;
        default =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "/Applications/1Password.app/Contents/MacOS/op-ssh-sign"
          else
            "op-ssh-sign";
        description = "The 1Password ssh signing helper, as a path or a command on `PATH`.";
      };

      agent = lib.mkOption {
        type = lib.types.str;
        default =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
          else
            "~/.1password/agent.sock";
        description = "Path to the 1Password ssh agent socket.";
      };
    };
  };
}
