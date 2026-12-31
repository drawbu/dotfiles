{ config, lib, ... }:
{
  config = lib.mkIf config.mod.profiles.desktop.enable {
    services.kanata = {
      enable = true;
      keyboards.default = {
        # tap-hold-press only sees keys outside defsrc with process-unmapped-keys.
        #
        # libinput takes the default PS/2 output for the built-in keyboard, so
        # typing would mark a closed lid as open.
        extraDefCfg = ''
          process-unmapped-keys yes
          linux-output-device-bus-type virtual
        '';
        # caps is esc when tapped, ctrl when held
        config = ''
          (defsrc
            caps
          )

          (defalias
            escctrl (tap-hold-press 200 200 esc lctrl)
          )

          (deflayer base
            @escctrl
          )
        '';
      };
    };
  };
}
