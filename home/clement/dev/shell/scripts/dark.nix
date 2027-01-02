{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "dark";
      runtimeInputs = with pkgs; [ libnotify ];
      text = ''
        theme=$(gsettings get org.gnome.desktop.interface color-scheme)
        if [ "$theme" = "'prefer-dark'" ]; then
          theme="light"
        else
          theme="dark"
        fi
        echo "$theme" > "$THEMEFILE"
        notify-send "Switching to $theme theme" -t 1000

        gtk_theme="adw-gtk3-dark";
        if [ "$theme" = "light" ]; then
          gtk_theme="adw-gtk3";
        fi

        gsettings set org.gnome.desktop.interface color-scheme "prefer-$theme"
        gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme"

        # redraw offsreen windows
        niri msg action force-send-frame-callbacks
      '';
    })
  ];
}
