{ pkgs, ... }:
let
  bar = pkgs.writeText "waybar-lite.json" (builtins.toJSON {
    layer = "top"; position = "top"; height = 42; spacing = 8;
    margin-top = 10; margin-left = 14; margin-right = 14; margin-bottom = 4;
    modules-left = [ "custom/menu" "custom/terminal" "custom/files" ];
    modules-center = [ "wlr/taskbar" ];
    modules-right = [ "tray" "network" "backlight" "battery" "clock" ];
    "custom/menu" = { format = "󰣇"; on-click = "${pkgs.fuzzel}/bin/fuzzel"; };
    "custom/terminal" = { format = ""; on-click = "${pkgs.foot}/bin/foot"; };
    "custom/files" = { format = ""; on-click = "${pkgs.pcmanfm}/bin/pcmanfm"; };
    "wlr/taskbar" = { format = "{icon}"; icon-size = 20; on-click = "activate"; tooltip-format = "{title}"; };
    tray = { icon-size = 18; spacing = 6; };
    network = { format-wifi = "  {signalStrength}%"; format-ethernet = "󰈀  LAN"; format-disconnected = "Нет сети"; on-click = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor"; };
    backlight = { format = "󰃠  {percent}%"; on-scroll-up = "${pkgs.brightnessctl}/bin/brightnessctl -c backlight set +5%"; on-scroll-down = "${pkgs.brightnessctl}/bin/brightnessctl -c backlight -n 1 set 5%-"; };
    battery = { format = "󰁹  {capacity}%"; format-charging = "󰂄  {capacity}%"; format-plugged = "󰂄  {capacity}%"; format-full = "󰁹  {capacity}%"; states = { warning = 20; critical = 10; }; };
    clock = { format = "{:%d.%m  %H:%M:%S}"; interval = 1; tooltip-format = "{:%A, %d %B %Y}"; };
  });
  css = pkgs.writeText "waybar-lite.css" ''
    * { font-family: "DejaVu Sans", "Symbols Nerd Font"; font-size: 13px; min-height: 0; border: none; }
    window#waybar { background: transparent; color: #eeeeee; }
    .modules-left, .modules-center, .modules-right { background: #242424; border: 1px solid #666666; border-radius: 12px; padding: 0 6px; }
    #custom-menu, #custom-terminal, #custom-files, #network, #backlight, #battery, #clock, #tray { padding: 0 10px; margin: 4px 1px; border-radius: 8px; transition: background-color 180ms ease-in-out; }
    #custom-menu, #custom-terminal, #custom-files { font-size: 20px; }
    #custom-menu { background: #494949; color: #b9d7ef; }
    #custom-menu:hover, #custom-terminal:hover, #custom-files:hover, #network:hover, #backlight:hover { background: #505050; }
    #clock { font-weight: bold; }
    #battery.warning { color: #ebcb8b; }
    #battery.critical { color: #ff8888; }
    #taskbar button { padding: 0 12px; margin: 4px 2px; border-radius: 8px; transition: background-color 180ms ease-in-out; }
    #taskbar button.active { background: #505050; }
    tooltip { background: #303030; color: #eeeeee; border-radius: 8px; }
  '';
in {
  programs.labwc.enable = true;
  hardware.graphics.enable = true;
  fonts.packages = [ pkgs.nerd-fonts.symbols-only ];
  environment.systemPackages = with pkgs; [ waybar swaybg fuzzel foot brightnessctl ];
  environment.etc."xdg/fuzzel/fuzzel.ini".text = ''
    [main]
    font=DejaVu Sans:size=12
    terminal=foot
    width=36
    lines=8
    horizontal-pad=18
    vertical-pad=12
    inner-pad=8
    [colors]
    background=242424ff
    text=eeeeeeff
    match=b9d7efff
    selection=494949ff
    selection-text=ffffffff
    selection-match=b9d7efff
    border=777777ff
    [border]
    width=1
    radius=12
  '';
  environment.etc."xdg/foot/foot.ini".text = ''
    [main]
    font=DejaVu Sans Mono:size=11
    pad=12x12
    [colors]
    foreground=eeeeee
    background=242424
  '';
  environment.etc."xdg/labwc/rc.xml".text = ''
    <?xml version="1.0"?>
    <labwc_config>
      <theme><name>Lite</name><cornerRadius>8</cornerRadius></theme>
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
