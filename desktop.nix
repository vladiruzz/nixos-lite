{ pkgs, ... }:
let
  theme = pkgs.writeTextDir "share/themes/Lite/openbox-3/themerc" ''
    border.width: 1
    padding.width: 6
    padding.height: 5
    window.active.border.color: #777777
    window.inactive.border.color: #454b55
    window.active.title.bg: Flat Solid
    window.active.title.bg.color: #383838
    window.inactive.title.bg: Flat Solid
    window.inactive.title.bg.color: #252525
    window.active.label.bg: Parentrelative
    window.inactive.label.bg: Parentrelative
    window.active.label.text.color: #f0f3f7
    window.inactive.label.text.color: #aab2bf
    window.active.button.unpressed.bg: Parentrelative
    window.active.button.unpressed.image.color: #eceff4
    window.inactive.button.unpressed.bg: Parentrelative
    window.inactive.button.unpressed.image.color: #aab2bf
    menu.items.bg: Flat Solid
    menu.items.bg.color: #252525
    menu.items.text.color: #eceff4
    menu.items.active.bg: Flat Solid
    menu.items.active.bg.color: #555555
    menu.items.active.text.color: #ffffff
    menu.title.bg: Flat Solid
    menu.title.bg.color: #383838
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
  rofiTheme = pkgs.writeText "lite.rasi" ''
    * { background-color: #252525; text-color: #eeeeee; font: "DejaVu Sans 12"; }
    window { width: 480px; border: 1px; border-color: #777777; padding: 16px; }
    mainbox { spacing: 12px; }
    inputbar { padding: 10px; background-color: #383838; children: [ prompt, entry ]; spacing: 8px; }
    listview { lines: 7; spacing: 4px; }
    element { padding: 9px; children: [ element-icon, element-text ]; spacing: 10px; }
    element selected { background-color: #555555; }
    element-icon { size: 24px; background-color: transparent; }
    element-text { background-color: transparent; text-color: inherit; }
  '';
  brightnessStatus = pkgs.writeShellScript "brightness-status" ''
    if value=$(${pkgs.brightnessctl}/bin/brightnessctl -c backlight -m 2>/dev/null); then
      printf 'Яркость %s\n' "$(printf '%s' "$value" | cut -d, -f4)"
    else
      printf 'Яркость —\n'
    fi
  '';
  panel = pkgs.writeText "tint2rc" ''
## Copyright (C) 2020-2026 Aditya Shakya <adi1090x@gmail.com>
##
## Configuration for tint2 panel.

#-------------------------------------
# Backgrounds
# Background 1: Panel, Tooltip
rounded = 0
border_width = 0
border_sides = TBLR
border_content_tint_weight = 0
background_content_tint_weight = 0
background_color = #252525 100
border_color = #000000 0
background_color_hover = #000000 0
border_color_hover = #000000 0
background_color_pressed = #000000 0
border_color_pressed = #000000 0

# Background 2: Battery, Button, Default task, Executor, Inactive desktop name, Normal task, Systray
rounded = 10
border_width = 0
border_sides = TBLR
border_content_tint_weight = 0
background_content_tint_weight = 0
background_color = #383838 100
border_color = #000000 0
background_color_hover = #383838 100
border_color_hover = #000000 0
background_color_pressed = #383838 100
border_color_pressed = #000000 0

# Background 3: Active desktop name, Active task
rounded = 10
border_width = 0
border_sides = TBLR
border_content_tint_weight = 0
background_content_tint_weight = 0
background_color = #626262 100
border_color = #000000 0
background_color_hover = #626262 100
border_color_hover = #000000 0
background_color_pressed = #626262 100
border_color_pressed = #000000 0

# Background 4: Iconified task
rounded = 10
border_width = 0
border_sides = TBLR
border_content_tint_weight = 0
background_content_tint_weight = 0
background_color = #a0a0a0 100
border_color = #000000 0
background_color_hover = #a0a0a0 100
border_color_hover = #000000 0
background_color_pressed = #a0a0a0 100
border_color_pressed = #000000 0

# Background 5: Urgent task
rounded = 10
border_width = 0
border_sides = TBLR
border_content_tint_weight = 0
background_content_tint_weight = 0
background_color = #e06b74 100
border_color = #000000 0
background_color_hover = #e06b74 100
border_color_hover = #000000 0
background_color_pressed = #e06b74 100
border_color_pressed = #000000 0

#-------------------------------------
# Panel
panel_items = PPPTSEBC
panel_size = 100% 40
panel_margin = 0 0
panel_padding = 6 6 6
panel_background_id = 1
wm_menu = 1
panel_dock = 0
panel_pivot_struts = 0
panel_position = top center horizontal
panel_layer = top
panel_monitor = all
panel_shrink = 0
autohide = 0
autohide_show_timeout = 0
autohide_hide_timeout = 0.5
autohide_height = 2
strut_policy = follow_size
panel_window_name = tint2
disable_transparency = 1
mouse_effects = 1
font_shadow = 0
mouse_hover_icon_asb = 100 0 10
mouse_pressed_icon_asb = 100 0 0
scale_relative_to_dpi = 0
scale_relative_to_screen_height = 0

#-------------------------------------
# Taskbar
taskbar_mode = single_desktop
taskbar_hide_if_empty = 0
taskbar_padding = 0 0 6
taskbar_background_id = 0
taskbar_active_background_id = 0
taskbar_name = 0
taskbar_hide_inactive_tasks = 0
taskbar_hide_different_monitor = 0
taskbar_hide_different_desktop = 0
taskbar_always_show_all_desktop_tasks = 0
taskbar_name_padding = 10 0
taskbar_name_background_id = 2
taskbar_name_active_background_id = 3
taskbar_name_font = DejaVu Sans 10
taskbar_name_font_color = #ffffff 100
taskbar_name_active_font_color = #ffffff 100
taskbar_distribute_size = 1
taskbar_sort_order = none
task_align = left

#-------------------------------------
# Task
task_text = 1
task_icon = 1
task_centered = 0
urgent_nb_of_blink = 6
task_maximum_size = 180 30
task_padding = 10 5 5
task_font = DejaVu Sans 10
task_tooltip = 1
task_thumbnail = 0
task_thumbnail_size = 256
task_font_color = #ffffff 100
task_normal_font_color = #ffffff 100
task_active_font_color = #ffffff 100
task_urgent_font_color = #ffffff 100
task_iconified_font_color = #252525 100
task_background_id = 2
task_normal_background_id = 2
task_active_background_id = 3
task_urgent_background_id = 5
task_iconified_background_id = 4
mouse_left = toggle_iconify
mouse_middle = shade
mouse_right = none
mouse_scroll_up = toggle
mouse_scroll_down = iconify

#-------------------------------------
# System tray (notification area)
systray_padding = 10 0 8
systray_background_id = 2
systray_sort = right2left
systray_icon_size = 22
systray_icon_asb = 100 0 0
systray_monitor = primary
systray_name_filter = 

#-------------------------------------
# Launcher
launcher_padding = 10 0 5
launcher_background_id = 2
launcher_icon_background_id = 0
launcher_icon_size = 20
launcher_icon_asb = 100 0 0
launcher_icon_theme_override = 0
startup_notifications = 1
launcher_tooltip = 1

#-------------------------------------
# Clock
time1_format = %H:%M
time2_format = %d.%m.%Y
time1_font = DejaVu Sans Bold 12
time1_timezone = 
time2_timezone = 
clock_font_color = #ffffff 100
clock_padding = 10 0
clock_background_id = 0
clock_tooltip = %A, %d %B %Y
clock_tooltip_timezone = 
clock_lclick_command = 
clock_rclick_command = 
clock_mclick_command = 
clock_uwheel_command = 
clock_dwheel_command = 

#-------------------------------------
# Battery
battery_tooltip = 1
battery_low_status = 20
battery_low_cmd = 
battery_full_cmd = 
bat1_font = DejaVu Sans Bold 11
battery_font_color = #ffffff 100
bat1_format = %p
bat2_format = %t
bat2_font = DejaVu Sans 8
battery_padding = 10 0
battery_background_id = 2
battery_hide = never
battery_lclick_command = 
battery_rclick_command = 
battery_mclick_command = 
battery_uwheel_command = 
battery_dwheel_command = 
ac_connected_cmd = 
ac_disconnected_cmd = 

#-------------------------------------
# NixOS adaptation
button = new
button_text = Меню
button_font = DejaVu Sans Bold 11
button_font_color = #ffffff 100
button_padding = 12 0
button_background_id = 2
button_lclick_command = ${pkgs.rofi}/bin/rofi -show drun -theme "${rofiTheme}"

button = new
button_text = Терминал
button_font = DejaVu Sans 10
button_font_color = #ffffff 100
button_background_id = 2
button_padding = 10 0
button_lclick_command = ${pkgs.lxterminal}/bin/lxterminal
button = new
button_text = Файлы
button_font = DejaVu Sans 10
button_font_color = #ffffff 100
button_background_id = 2
button_padding = 10 0
button_lclick_command = ${pkgs.pcmanfm}/bin/pcmanfm

execp = new
execp_command = ${brightnessStatus}
execp_interval = 5
execp_font = DejaVu Sans 10
execp_font_color = #ffffff 100
execp_padding = 10 0
execp_background_id = 2
execp_tooltip = Колесо мыши: регулировка яркости
execp_uwheel_command = ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%
execp_dwheel_command = ${pkgs.brightnessctl}/bin/brightnessctl -c backlight -n 1 set 5%-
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
        <keybind key="W-space"><action name="Execute"><command>${pkgs.rofi}/bin/rofi -show drun -theme ${rofiTheme}</command></action></keybind>
        <keybind key="XF86MonBrightnessUp"><action name="Execute"><command>${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%</command></action></keybind>
        <keybind key="XF86MonBrightnessDown"><action name="Execute"><command>${pkgs.brightnessctl}/bin/brightnessctl -c backlight -n 1 set 5%-</command></action></keybind>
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
    ${pkgs.xorg.xset}/bin/xset s off
    ${pkgs.xorg.xset}/bin/xset +dpms
    ${pkgs.xorg.xset}/bin/xset dpms 0 0 300
    ${pkgs.xorg.xsetroot}/bin/xsetroot -solid '#4a4a4a'
    ${pkgs.tint2}/bin/tint2 -c "${panel}" &
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
  '';
in {
  environment.systemPackages = [ pkgs.brightnessctl pkgs.rofi pkgs.tint2 pkgs.gnome-themes-extra pkgs.adwaita-icon-theme theme ];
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
