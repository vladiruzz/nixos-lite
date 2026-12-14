{ pkgs, ... }:
let
  menu = pkgs.writeText "openbox-menu.xml" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <openbox_menu xmlns="http://openbox.org/3.4/menu">
      <menu id="root-menu" label="Приложения">
        <item label="Терминал"><action name="Execute"><command>${pkgs.lxterminal}/bin/lxterminal</command></action></item>
        <item label="Файлы"><action name="Execute"><command>${pkgs.pcmanfm}/bin/pcmanfm</command></action></item>
        <item label="Настройки внешнего вида"><action name="Execute"><command>${pkgs.lxappearance}/bin/lxappearance</command></action></item>
        <separator/>
        <item label="Выйти"><action name="Exit"/></item>
      </menu>
    </openbox_menu>
  '';
in {
  services.xserver.displayManager.sessionCommands = ''
    mkdir -p "$HOME/.config/openbox"
    ln -sfn "${menu}" "$HOME/.config/openbox/menu.xml"
    ${pkgs.lxpanel}/bin/lxpanel &
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
    ${pkgs.pcmanfm}/bin/pcmanfm --desktop &
  '';
}
