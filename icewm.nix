{ pkgs, ... }:
let
  brightness = pkgs.writeShellScript "brightness-menu" ''
    level=$(printf '%s\n' 10 25 50 75 100 | ${pkgs.dmenu}/bin/dmenu -p 'Яркость (%)' -nb '#c0c0c0' -nf '#000000' -sb '#000080' -sf '#ffffff') || exit 0
    case "$level" in 10|25|50|75|100) ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set "$level%";; esac
  '';
  config = pkgs.writeTextDir "theme" ''Theme="win95/default.theme"'';
  prefs = pkgs.writeText "icewm-prefoverrides" ''
    TaskBarShowAPMStatus=1
    TaskBarShowAPMGraph=0
    TaskBarShowAPMTime=0
    TaskBarShowClock=1
    TaskBarShowTray=1
    TaskBarShowNetStatus=0
    TaskBarShowCPUStatus=0
    TaskBarShowMEMStatus=0
    TaskBarShowWorkspaces=0
    TaskBarAtTop=0
    DesktopBackgroundColor="#808080"
    TimeFormat="%H:%M:%S"
  '';
  menu = pkgs.writeText "icewm-menu" ''
    prog "Терминал" utilities-terminal ${pkgs.lxterminal}/bin/lxterminal
    prog "Файлы" system-file-manager ${pkgs.pcmanfm}/bin/pcmanfm
    prog "Сеть" preferences-system-network ${pkgs.networkmanagerapplet}/bin/nm-connection-editor
    prog "Яркость" display-brightness ${brightness}
    prog "Монитор системы" utilities-system-monitor ${pkgs.lxterminal}/bin/lxterminal -e htop
  '';
  toolbar = pkgs.writeText "icewm-toolbar" ''
    prog "Терминал" utilities-terminal ${pkgs.lxterminal}/bin/lxterminal
    prog "Файлы" system-file-manager ${pkgs.pcmanfm}/bin/pcmanfm
    prog "Яркость" display-brightness ${brightness}
  '';
  keys = pkgs.writeText "icewm-keys" ''
    key "Super+Return" ${pkgs.lxterminal}/bin/lxterminal
    key "Super+e" ${pkgs.pcmanfm}/bin/pcmanfm
    key "XF86MonBrightnessUp" ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%
    key "XF86MonBrightnessDown" ${pkgs.brightnessctl}/bin/brightnessctl -c backlight -n 1 set 5%-
  '';
  startup = pkgs.writeShellScript "icewm-startup" ''
    export GTK_THEME=Chicago95
    ${pkgs.xorg.xsetroot}/bin/xsetroot -solid '#808080'
    ${pkgs.xorg.xset}/bin/xset s off
    ${pkgs.xorg.xset}/bin/xset +dpms
    ${pkgs.xorg.xset}/bin/xset dpms 0 0 300
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
  '';
  gtk3 = pkgs.writeText "icewm-gtk3" ''
    [Settings]
    gtk-theme-name=Chicago95
    gtk-icon-theme-name=Chicago95
    gtk-font-name=DejaVu Sans 10
    gtk-application-prefer-dark-theme=0
  '';
  gtk2 = pkgs.writeText "icewm-gtk2" ''
    gtk-theme-name="Chicago95"
    gtk-icon-theme-name="Chicago95"
    gtk-font-name="DejaVu Sans 10"
  '';
in {
  services.xserver.windowManager.icewm.enable = true;
  environment.systemPackages = with pkgs; [ chicago95 lxterminal brightnessctl dmenu adwaita-icon-theme ];
  services.xserver.displayManager.sessionCommands = ''
    mkdir -p "$HOME/.config/icewm" "$HOME/.config/gtk-3.0"
    ln -sfn "${config}/theme" "$HOME/.config/icewm/theme"
    ln -sfn "${prefs}" "$HOME/.config/icewm/prefoverrides"
    ln -sfn "${menu}" "$HOME/.config/icewm/menu"
    ln -sfn "${toolbar}" "$HOME/.config/icewm/toolbar"
    ln -sfn "${keys}" "$HOME/.config/icewm/keys"
    ln -sfn "${startup}" "$HOME/.config/icewm/startup"
    ln -sfn "${gtk3}" "$HOME/.config/gtk-3.0/settings.ini"
    ln -sfn "${gtk2}" "$HOME/.gtkrc-2.0"
  '';
}
