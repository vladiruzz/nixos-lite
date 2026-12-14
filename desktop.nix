{ pkgs, ... }:
let
  wallpaperSvg = pkgs.writeText "lite-mountains.svg" ''
    <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">
<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#101827"/><stop offset="1" stop-color="#35465b"/></linearGradient><linearGradient id="sun" x2="0" y2="1"><stop stop-color="#f5c6a5"/><stop offset="1" stop-color="#d88479"/></linearGradient></defs>
<path fill="url(#sky)" d="M0 0H1920V1080H0z"/>
<circle cx="1400" cy="390" r="150" fill="url(#sun)"/>
<path fill="#506379" d="M0 760 310 390 480 580 760 260 1010 600 1220 420 1520 740 1730 480 1920 690V1080H0Z"/>
<path fill="#8796a4" d="m605 442 155-182 157 214-104-49-53 30-52-51zM237 477l73-87 83 93-78-31-32 20z"/>
<path fill="#34465a" d="M0 825 350 590 600 760 900 510 1210 790 1520 600 1920 820V1080H0Z"/>
<path fill="#253446" d="M0 890 270 730 620 910 920 700 1330 900 1640 710 1920 890V1080H0Z"/>
<path fill="#172333" d="M0 970 340 875 680 1010 1050 875 1390 990 1710 850 1920 960V1080H0Z"/>
<path fill="#111b28" d="M0 1030 480 980 900 1050 1400 980 1920 1040V1080H0Z"/>
</svg>
  '';
  wallpaper = pkgs.runCommand "lite-wallpaper.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
    rsvg-convert "${wallpaperSvg}" -o "$out"
  '';
  theme = pkgs.writeTextDir "share/themes/Lite/openbox-3/themerc" ''
    border.width: 1
    padding.width: 6
    padding.height: 5
    window.active.border.color: #5e81ac
    window.inactive.border.color: #454b55
    window.active.title.bg: Flat Solid
    window.active.title.bg.color: #303640
    window.inactive.title.bg: Flat Solid
    window.inactive.title.bg.color: #252930
    window.active.label.bg: Parentrelative
    window.inactive.label.bg: Parentrelative
    window.active.label.text.color: #f0f3f7
    window.inactive.label.text.color: #aab2bf
    window.active.button.unpressed.bg: Parentrelative
    window.active.button.unpressed.image.color: #eceff4
    window.inactive.button.unpressed.bg: Parentrelative
    window.inactive.button.unpressed.image.color: #aab2bf
    menu.items.bg: Flat Solid
    menu.items.bg.color: #252930
    menu.items.text.color: #eceff4
    menu.items.active.bg: Flat Solid
    menu.items.active.bg.color: #40536b
    menu.items.active.text.color: #ffffff
    menu.title.bg: Flat Solid
    menu.title.bg.color: #303640
    menu.title.text.color: #ffffff
  '';
  gtk3 = pkgs.writeText "gtk-settings.ini" ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-icon-theme-name=Adwaita
    gtk-font-name=DejaVu Sans 10
    gtk-application-prefer-dark-theme=1
  '';
  gtk2 = pkgs.writeText "gtkrc" ''
    gtk-theme-name="Adwaita-dark"
    gtk-icon-theme-name="Adwaita"
    gtk-font-name="DejaVu Sans 10"
  '';
  panel = pkgs.writeText "tint2rc" ''
    rounded = 8
    border_width = 1
    background_color = #141e2b 100
    border_color = #61758b 100
    rounded = 5
    border_width = 0
    background_color = #40536b 100
    border_color = #40536b 100
    panel_items = PPPTSBC
    panel_position = top center horizontal
    panel_size = 96% 42
    panel_margin = 0 10
    panel_padding = 12 4 8
    panel_background_id = 1
    panel_dock = 0
    panel_layer = top
    strut_policy = follow_size
    taskbar_mode = single_desktop
    taskbar_padding = 0 0 4
    taskbar_background_id = 0
    task_text = 1
    task_icon = 1
    task_centered = 0
    task_maximum_size = 240 34
    task_padding = 8 2 4
    task_font = DejaVu Sans 11
    task_font_color = #d8dee9 100
    task_active_font_color = #eceff4 100
    task_background_id = 0
    task_active_background_id = 2
    systray_padding = 4 0 4
    systray_background_id = 0
    systray_icon_size = 22
    time1_format = %H:%M
    time1_font = DejaVu Sans Bold 12
    time2_format = %a, %d.%m
    time2_font = DejaVu Sans 9
    clock_font_color = #eceff4 100
    clock_padding = 8 0
    clock_background_id = 0
    battery = 1
    battery_hide = never
    bat1_format = %p
    bat2_format = %t
    battery_tooltip_enabled = 1
    battery_low_status = 15
    battery_font_color = #d8dee9 100
    battery_padding = 6 0
    battery_background_id = 0
    bat1_font = DejaVu Sans Bold 12
    bat2_font = DejaVu Sans 9
    button = new
    button_text = NIXOS
    button_font = DejaVu Sans Bold 11
    button_font_color = #f5c6a5 100
    button_background_id = 2
    button_padding = 12 0 0
    button_lclick_command = ${pkgs.xdotool}/bin/xdotool key super+space
    button = new
    button_text = Терминал
    button_font = DejaVu Sans 11
    button_font_color = #eceff4 100
    button_background_id = 0
    button_padding = 10 0 0
    button_lclick_command = ${pkgs.lxterminal}/bin/lxterminal
    button = new
    button_text = Файлы
    button_font = DejaVu Sans 11
    button_font_color = #eceff4 100
    button_background_id = 0
    button_padding = 10 0 0
    button_lclick_command = ${pkgs.pcmanfm}/bin/pcmanfm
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
      <theme><name>Lite</name><titleLayout>NLIMC</titleLayout><font place="ActiveWindow"><name>DejaVu Sans</name><size>10</size></font></theme>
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
    ${pkgs.feh}/bin/feh --no-fehbg --bg-fill "${wallpaper}"
    ${pkgs.tint2}/bin/tint2 -c "${panel}" &
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
  '';
in {
  environment.systemPackages = [ pkgs.feh pkgs.tint2 pkgs.gnome-themes-extra pkgs.adwaita-icon-theme theme ];
  services.xserver.displayManager.sessionCommands = ''
    mkdir -p "$HOME/.config/openbox" "$HOME/.config/gtk-3.0" "$HOME/.themes"
    ln -sfn "${theme}/share/themes/Lite" "$HOME/.themes/Lite"
    ln -sfn "${gtk3}" "$HOME/.config/gtk-3.0/settings.ini"
    ln -sfn "${gtk2}" "$HOME/.gtkrc-2.0"
    ln -sfn "${menu}" "$HOME/.config/openbox/menu.xml"
    ln -sfn "${rc}" "$HOME/.config/openbox/rc.xml"
    ln -sfn "${startup}" "$HOME/.config/openbox/autostart"
  '';
}
