{ pkgs, ... }:
let
  panel = pkgs.writeText "tint2rc" ''
    rounded = 0
    border_width = 0
    background_color = #2e3440 100
    border_color = #2e3440 100
    rounded = 0
    border_width = 0
    background_color = #434c5e 100
    border_color = #434c5e 100
    panel_items = TSCB
    panel_position = bottom center horizontal
    panel_size = 100% 30
    panel_margin = 0 0
    panel_padding = 6 0 6
    panel_background_id = 1
    panel_dock = 0
    panel_layer = top
    strut_policy = follow_size
    taskbar_mode = single_desktop
    taskbar_padding = 0 0 4
    taskbar_background_id = 1
    task_text = 1
    task_icon = 0
    task_centered = 0
    task_maximum_size = 200 30
    task_padding = 8 2 4
    task_font = DejaVu Sans 9
    task_font_color = #d8dee9 100
    task_active_font_color = #eceff4 100
    task_background_id = 1
    task_active_background_id = 2
    systray_padding = 4 0 4
    systray_background_id = 1
    systray_icon_size = 18
    time1_format = %H:%M
    time1_font = DejaVu Sans Bold 10
    time2_format = %d.%m
    time2_font = DejaVu Sans 7
    clock_font_color = #eceff4 100
    clock_padding = 8 0
    clock_background_id = 1
    battery = 1
    battery_low_status = 15
    battery_font_color = #d8dee9 100
    battery_padding = 6 0
    battery_background_id = 1
    bat1_font = DejaVu Sans 9
    bat2_font = DejaVu Sans 7
  '';
  menu = pkgs.writeText "openbox-menu.xml" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <openbox_menu xmlns="http://openbox.org/3.4/menu">
      <menu id="root-menu" label="Приложения">
        <item label="Терминал"><action name="Execute"><command>${pkgs.lxterminal}/bin/lxterminal</command></action></item>
        <item label="Файлы"><action name="Execute"><command>${pkgs.pcmanfm}/bin/pcmanfm</command></action></item>
        <separator/>
        <item label="Выйти"><action name="Exit"/></item>
      </menu>
    </openbox_menu>
  '';
  rc = pkgs.writeText "openbox-rc.xml" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <openbox_config xmlns="http://openbox.org/3.4/rc">
      <theme><name>Onyx</name><titleLayout>NLIMC</titleLayout><font place="ActiveWindow"><name>DejaVu Sans</name><size>10</size></font></theme>
      <desktops><number>1</number></desktops>
      <keyboard>
        <keybind key="W-Return"><action name="Execute"><command>${pkgs.lxterminal}/bin/lxterminal</command></action></keybind>
        <keybind key="W-e"><action name="Execute"><command>${pkgs.pcmanfm}/bin/pcmanfm</command></action></keybind>
        <keybind key="A-F4"><action name="Close"/></keybind>
        <keybind key="A-Tab"><action name="NextWindow"/></keybind>
        <keybind key="W-space"><action name="ShowMenu"><menu>root-menu</menu></action></keybind>
      </keyboard>
      <mouse>
        <context name="Root"><mousebind button="Right" action="Press"><action name="ShowMenu"><menu>root-menu</menu></action></mousebind></context>
        <context name="Titlebar">
          <mousebind button="Left" action="Drag"><action name="Move"/></mousebind>
          <mousebind button="Left" action="DoubleClick"><action name="ToggleMaximize"/></mousebind>
        </context>
        <context name="Frame">
          <mousebind button="A-Left" action="Drag"><action name="Move"/></mousebind>
          <mousebind button="A-Right" action="Drag"><action name="Resize"/></mousebind>
        </context>
        <context name="Close"><mousebind button="Left" action="Click"><action name="Close"/></mousebind></context>
        <context name="Maximize"><mousebind button="Left" action="Click"><action name="ToggleMaximize"/></mousebind></context>
        <context name="Iconify"><mousebind button="Left" action="Click"><action name="Iconify"/></mousebind></context>
      </mouse>
      <menu><file>menu.xml</file></menu>
    </openbox_config>
  '';
  startup = pkgs.writeShellScript "openbox-autostart" ''
    ${pkgs.xorg.xsetroot}/bin/xsetroot -solid '#242933'
    ${pkgs.tint2}/bin/tint2 -c "${panel}" &
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
  '';
in {
  environment.systemPackages = [ pkgs.tint2 ];
  services.xserver.displayManager.sessionCommands = ''
    mkdir -p "$HOME/.config/openbox"
    ln -sfn "${menu}" "$HOME/.config/openbox/menu.xml"
    ln -sfn "${rc}" "$HOME/.config/openbox/rc.xml"
    ln -sfn "${startup}" "$HOME/.config/openbox/autostart"
  '';
}
