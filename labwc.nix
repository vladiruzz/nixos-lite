{ pkgs, ... }:
let
  bar = pkgs.writeText "waybar-lite.json" (builtins.toJSON {
    layer = "top"; position = "top"; height = 36; spacing = 6;
    modules-left = [ "custom/menu" "custom/terminal" "custom/files" "wlr/taskbar" ];
    modules-right = [ "tray" "network" "backlight" "battery" "clock" ];
    "custom/menu" = { format = "Меню"; on-click = "${pkgs.fuzzel}/bin/fuzzel"; };
    "custom/terminal" = { format = "Терминал"; on-click = "${pkgs.foot}/bin/foot"; };
    "custom/files" = { format = "Файлы"; on-click = "${pkgs.pcmanfm}/bin/pcmanfm"; };
    "wlr/taskbar" = { format = "{icon}"; icon-size = 20; on-click = "activate"; tooltip-format = "{title}"; };
    tray = { icon-size = 18; spacing = 6; };
    network = { format-wifi = "{essid} {signalStrength}%"; format-ethernet = "LAN"; format-disconnected = "Нет сети"; on-click = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor"; };
    backlight = { format = "Яркость {percent}%"; on-scroll-up = "${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%"; on-scroll-down = "${pkgs.brightnessctl}/bin/brightnessctl -c backlight -n 1 set 5%-"; };
    battery = { format = "BAT {capacity}%"; format-charging = "AC {capacity}%"; format-plugged = "AC {capacity}%"; format-full = "BAT {capacity}%"; states = { warning = 20; critical = 10; }; };
    clock = { format = "{:%d.%m  %H:%M:%S}"; interval = 1; tooltip-format = "{:%A, %d %B %Y}"; };
  });
  css = pkgs.writeText "waybar-lite.css" ''
    * { font-family: DejaVu Sans; font-size: 12px; min-height: 0; border: none; }
    window#waybar { background: #252525; color: #ededed; }
    #custom-menu, #custom-terminal, #custom-files, #network, #backlight, #battery, #clock, #tray { background: #383838; border-radius: 6px; margin: 5px 0; padding: 0 10px; }
    #custom-menu { background: #555555; font-weight: bold; margin-left: 6px; }
    #clock { margin-right: 6px; font-weight: bold; }
    #battery.warning { color: #ebcb8b; }
    #battery.critical { color: #ff8888; }
    #taskbar button { padding: 0 8px; margin: 5px 2px; border-radius: 6px; }
    #taskbar button.active { background: #555555; }
    tooltip { background: #303030; color: #eeeeee; }
  '';
in {
  programs.labwc.enable = true;
  hardware.graphics.enable = true;
  environment.systemPackages = with pkgs; [ waybar swaybg fuzzel foot brightnessctl ];
  environment.etc."xdg/labwc/rc.xml".text = ''
    <?xml version="1.0"?>
    <labwc_config>
      <theme><name>Lite</name></theme>
      <keyboard>
        <default/>
        <keybind key="W-Return"><action name="Execute" command="${pkgs.foot}/bin/foot"/></keybind>
        <keybind key="W-e"><action name="Execute" command="${pkgs.pcmanfm}/bin/pcmanfm"/></keybind>
        <keybind key="W-space"><action name="Execute" command="${pkgs.fuzzel}/bin/fuzzel"/></keybind>
        <keybind key="XF86MonBrightnessUp"><action name="Execute" command="${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%"/></keybind>
        <keybind key="XF86MonBrightnessDown"><action name="Execute" command="${pkgs.brightnessctl}/bin/brightnessctl -c backlight -n 1 set 5%-"/></keybind>
      </keyboard>
    </labwc_config>
  '';
  environment.etc."xdg/labwc/environment".text = ''
    XKB_DEFAULT_LAYOUT=us,ru
    XKB_DEFAULT_OPTIONS=grp:alt_shift_toggle
  '';
  environment.etc."xdg/labwc/autostart".text = ''
    ${pkgs.swaybg}/bin/swaybg -c '#4a4a4a' &
    ${pkgs.waybar}/bin/waybar -c "${bar}" -s "${css}" &
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
  '';
  environment.etc."xdg/labwc/menu.xml".text = ''
    <openbox_menu>
      <menu id="root-menu" label="Приложения">
        <item label="Терминал"><action name="Execute" command="${pkgs.foot}/bin/foot"/></item>
        <item label="Файлы"><action name="Execute" command="${pkgs.pcmanfm}/bin/pcmanfm"/></item>
        <item label="Выйти"><action name="Exit"/></item>
      </menu>
    </openbox_menu>
  '';
}
