{ pkgs, ... }:
let
  brightnessWidget = pkgs.writeShellScriptBin "lite-brightness" ''
    value=$(${pkgs.brightnessctl}/bin/brightnessctl -c backlight -m 2>/dev/null | ${pkgs.gawk}/bin/awk -F, 'NR==1 {sub(/%/,"",$4); print $4}')
    case "$value" in
      ""|*[!0-9]*) exec ${pkgs.zenity}/bin/zenity --error --text="Регулировка яркости недоступна";;
    esac
    if [ "$value" -lt 5 ]; then value=5; fi
    ${pkgs.zenity}/bin/zenity --scale --title="Яркость экрана" --text="Яркость (%)" \
      --min-value=5 --max-value=100 --value="$value" --step=1 --print-partial --width=360 --ok-label="Готово" |
      while IFS= read -r level; do
        case "$level" in ""|*[!0-9]*) continue;; esac
        [ "$level" -ge 5 ] && [ "$level" -le 100 ] &&
          ${pkgs.brightnessctl}/bin/brightnessctl -q -c backlight set "$level%"
      done
  '';

  terminal = pkgs.writeShellScriptBin "lite-terminal" ''
    exec ${pkgs.alacritty}/bin/alacritty --config-file /etc/xdg/lite-openbox/alacritty.toml "$@"
  '';
  network = pkgs.writeShellScript "lite-network-status" ''
    export LC_ALL=C
    dev=$(${pkgs.networkmanager}/bin/nmcli -t -f DEVICE,TYPE,STATE device status | awk -F: '$3=="connected" && ($2=="wifi" || $2=="ethernet"){print $1; exit}')
    if [ -z "$dev" ]; then printf '%%{F#d08782}NET offline%%{F-}\n'; exit 0; fi
    addr=$(${pkgs.networkmanager}/bin/nmcli -g IP4.ADDRESS device show "$dev" | head -n 1 | cut -d/ -f1)
    printf 'NET %s\n' "$addr"
  '';
  battery = pkgs.writeShellScript "lite-battery-status" ''
    for p in /sys/class/power_supply/*; do
      [ -r "$p/type" ] && [ "$(cat "$p/type")" = Battery ] || continue
      [ -r "$p/capacity" ] || continue
      level="$(cat "$p/capacity")"
      status="$(cat "$p/status" 2>/dev/null || true)"
      color="#cbd0c8"
      if [ "$status" = Charging ] || [ "$status" = Full ]; then color="#c8cb93"
      elif [ "$level" -le 10 ]; then color="#d08782"
      elif [ "$level" -le 25 ]; then color="#d4bc89"
      fi
      printf '%%{F%s}BAT %s%%%%{F-}\n' "$color" "$level"
      exit
    done
    printf 'AC\n'
  '';
  backlight = pkgs.writeShellScript "lite-backlight-status" ''
    value=$(${pkgs.brightnessctl}/bin/brightnessctl -c backlight -m 2>/dev/null | cut -d, -f4 | head -n 1)
    printf 'BRI %s\n' "$value"
  '';
  volume = pkgs.writeShellScript "lite-volume-status" ''
    ${pkgs.wireplumber}/bin/wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{if ($3=="[MUTED]") print "VOL mute"; else printf "VOL %.0f%%\n", $2*100}'
  '';
  usageStatus = pkgs.writeShellScript "lite-usage-status" ''
    export LC_ALL=C
    paint() {
      value="$1"
      warning="$2"
      critical="$3"
      shift 3
      color="#cbd0c8"
      if [ "$value" -ge "$critical" ]; then color="#d08782"
      elif [ "$value" -ge "$warning" ]; then color="#d4bc89"
      fi
      printf '%%{F%s}%s%%{F-}\n' "$color" "$*"
    }
    case "$1" in
      cpu)
        sample() {
          read -r label user nice system idle iowait irq softirq steal rest < /proc/stat
          busy=$((user + nice + system + irq + softirq + steal))
          total=$((busy + idle + iowait))
        }
        sample
        old_busy=$busy
        old_total=$total
        ${pkgs.coreutils}/bin/sleep 1
        sample
        delta=$((total - old_total))
        [ "$delta" -gt 0 ] || exit 0
        percent=$((100 * (busy - old_busy) / delta))
        paint "$percent" 65 85 "CPU $percent%"
        ;;
      memory)
        read -r percent used total < <(${pkgs.gawk}/bin/awk '
          $1=="MemTotal:" {t=$2}
          $1=="MemAvailable:" {a=$2}
          END {
            if(t>0) {
              u=t-a
              if(u<0)u=0
              if(u>=1048576) used=sprintf("%.2fG",u/1048576)
              else used=sprintf("%.0fM",u/1024)
              printf "%d %s %.2fG\n",100*u/t,used,t/1048576
            }
          }' /proc/meminfo)
        [ -n "$percent" ] || exit 0
        paint "$percent" 70 90 "RAM $used/$total $percent%"
        ;;
      disk)
        read -r percent used total < <(${pkgs.coreutils}/bin/df -B1 --output=size,used,pcent / | ${pkgs.gawk}/bin/awk '
          NR==2 {sub(/%/,"",$3); printf "%d %.1fG %.0fG\n",$3,$2/1073741824,$1/1073741824}')
        [ -n "$percent" ] || exit 0
        paint "$percent" 75 90 "SSD $used/$total $percent%"
        ;;
    esac
  '';
  theme = pkgs.writeTextDir "share/themes/Lite-Afterpiece/openbox-3/themerc" ''
    border.width: 1
    padding.width: 5
    padding.height: 3
    window.active.border.color: #45484a
    window.inactive.border.color: #303234
    window.active.title.bg: Solid Flat
    window.active.title.bg.color: #292b2d
    window.inactive.title.bg: Solid Flat
    window.inactive.title.bg.color: #242628
    window.active.label.bg: Parentrelative
    window.inactive.label.bg: Parentrelative
    window.active.label.text.color: #d9dcce
    window.inactive.label.text.color: #858880
    window.label.text.justify: center
    window.active.handle.bg: Solid Flat
    window.active.handle.bg.color: #292b2d
    window.inactive.handle.bg: Solid Flat
    window.inactive.handle.bg.color: #242628
    window.active.grip.bg: Solid Flat
    window.active.grip.bg.color: #36393b
    window.inactive.grip.bg: Solid Flat
    window.inactive.grip.bg.color: #303234
    window.handle.width: 4
    window.active.button.unpressed.bg: Parentrelative
    window.active.button.unpressed.image.color: #b9bbaa
    window.inactive.button.unpressed.bg: Parentrelative
    window.inactive.button.unpressed.image.color: #777a74
    window.active.button.hover.bg: Solid Flat
    window.active.button.hover.bg.color: #45484a
    window.active.button.hover.image.color: #e5e8dc
    window.active.button.pressed.bg: Solid Flat
    window.active.button.pressed.bg.color: #59614a
    window.active.button.pressed.image.color: #eeeeee
    menu.border.width: 1
    menu.border.color: #45484a
    menu.items.bg: Solid Flat
    menu.items.bg.color: #252729
    menu.items.text.color: #d9dcce
    menu.items.active.bg: Solid Flat
    menu.items.active.bg.color: #414a38
    menu.items.active.text.color: #e6e9d9
    menu.items.disabled.text.color: #777a74
    menu.title.bg: Solid Flat
    menu.title.bg.color: #292b2d
    menu.title.text.color: #c8cb93
  '';
  menu = pkgs.writeText "lite-openbox-menu.xml" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <openbox_menu xmlns="http://openbox.org/3.4/menu">
      <menu id="root-menu" label="Приложения">
        <item label="Регистратор E-502"><action name="Execute"><command>elcard-gui</command></action></item>
        <separator/>
        <item label="Приложения"><action name="Execute"><command>rofi -show drun -theme /etc/xdg/lite-openbox/rofi.rasi</command></action></item>
        <item label="Терминал"><action name="Execute"><command>lite-terminal</command></action></item>
        <item label="Файлы"><action name="Execute"><command>thunar</command></action></item>
        <separator/>
        <item label="Сеть"><action name="Execute"><command>networkmanager_dmenu --config /etc/xdg/lite-openbox/network.ini</command></action></item>
        <item label="Яркость"><action name="Execute"><command>lite-brightness</command></action></item>
        <item label="Монитор системы"><action name="Execute"><command>lite-terminal -e btop</command></action></item>
        <separator/>
        <item label="Выход"><action name="Exit"/></item>
      </menu>
    </openbox_menu>
  '';
  rc = pkgs.runCommand "lite-openbox-rc.xml" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    python - "${pkgs.openbox}/etc/xdg/openbox/rc.xml" "$out" <<'PY'
    import sys, xml.etree.ElementTree as E
    ns = "http://openbox.org/3.4/rc"
    E.register_namespace("", ns)
    tag = lambda n: "{"+ns+"}"+n
    tree = E.parse(sys.argv[1])
    root = tree.getroot()
    def setval(path, value):
        node = root
        for part in path.split("/"):
            nxt = node.find(tag(part))
            if nxt is None: nxt = E.SubElement(node, tag(part))
            node = nxt
        node.text = value
    setval("theme/name", "Lite-Afterpiece")
    setval("theme/titleLayout", "NLIMC")
    setval("desktops/number", "4")
    setval("focus/followMouse", "no")
    setval("menu/file", "menu.xml")
    for node in root.findall(tag("theme")+"/"+tag("font")):
        for name, value in (("name","DejaVu Sans"),("size","9")):
            child = node.find(tag(name))
            if child is not None: child.text=value
    keyboard=root.find(tag("keyboard"))
    for key, cmd in {
        "W-Return":"lite-terminal", "W-e":"thunar",
        "W-space":"rofi -show drun -theme /etc/xdg/lite-openbox/rofi.rasi",
        "XF86MonBrightnessUp":"brightnessctl -c backlight set +5%",
        "XF86MonBrightnessDown":"brightnessctl -c backlight -n 1 set 5%-"
    }.items():
        for old in list(keyboard):
            if old.get("key")==key: keyboard.remove(old)
        kb=E.SubElement(keyboard,tag("keybind"),{"key":key})
        action=E.SubElement(kb,tag("action"),{"name":"Execute"})
        E.SubElement(action,tag("command")).text=cmd
    tree.write(sys.argv[2],encoding="utf-8",xml_declaration=True)
    PY
  '';
  bar = pkgs.writeText "lite-polybar.ini" ''
    [colors]
    bg = #202223
    fg = #cbd0c8
    accent = #c8cb93
    muted = #8a8d85

    [bar/main]
    width = 99%
    offset-x = 0.5%
    offset-y = 4
    height = 27
    radius = 4
    background = ${"$"}{colors.bg}
    foreground = ${"$"}{colors.fg}
    border-size = 1
    border-color = #444648
    padding = 1
    module-margin = 0
    padding-left = 1
    padding-right = 1
    separator = "|"
    separator-foreground = #555951
    font-0 = DejaVu Sans Mono:size=9;2
    modules-left = menu desktops windows title
    modules-right = disk memory cpu brightness volume battery keyboard network tray date
    enable-ipc = true
    wm-restack = generic
    cursor-click = pointer

    [settings]
    pseudo-transparency = true

    [module/menu]
    type = custom/text
    content = MENU
    content-foreground = ${"$"}{colors.accent}
    click-left = rofi -show drun -theme /etc/xdg/lite-openbox/rofi.rasi
    click-right = rofi -show window -theme /etc/xdg/lite-openbox/rofi.rasi

    [module/desktops]
    type = internal/xworkspaces
    label-active = %index%
    label-active-foreground = ${"$"}{colors.accent}
    label-active-underline = ${"$"}{colors.accent}
    label-active-padding = 1
    label-occupied = %index%
    label-occupied-padding = 1
    label-empty = %index%
    label-empty-foreground = ${"$"}{colors.muted}
    label-empty-padding = 1

    [module/windows]
    type = custom/text
    content = Окна
    click-left = rofi -show window -theme /etc/xdg/lite-openbox/rofi.rasi

    [module/title]
    type = internal/xwindow
    label = %title:0:16:...%
    label-empty = Рабочий стол

    [module/disk]
    type = custom/script
    exec = ${usageStatus} disk
    interval = 60
    click-left = lite-terminal -e btop

    [module/memory]
    type = custom/script
    exec = ${usageStatus} memory
    interval = 5
    click-left = lite-terminal -e btop

    [module/cpu]
    type = custom/script
    exec = ${usageStatus} cpu
    interval = 5
    click-left = lite-terminal -e btop

    [module/brightness]
    type = custom/script
    exec = ${backlight}
    interval = 2
    click-left = lite-brightness
    scroll-up = brightnessctl -c backlight set +5%
    scroll-down = brightnessctl -c backlight -n 1 set 5%-

    [module/volume]
    type = custom/script
    exec = ${volume}
    interval = 3
    click-left = pavucontrol
    click-right = wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
    scroll-up = wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
    scroll-down = wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-

    [module/battery]
    type = custom/script
    exec = ${battery}
    interval = 30

    [module/keyboard]
    type = custom/script
    exec = ${pkgs.xkb-switch}/bin/xkb-switch -p
    interval = 1
    click-left = ${pkgs.xkb-switch}/bin/xkb-switch -n

    [module/network]
    type = custom/script
    exec = ${network}
    interval = 10
    click-left = networkmanager_dmenu --config /etc/xdg/lite-openbox/network.ini
    click-right = nm-connection-editor

    [module/tray]
    type = internal/tray
    tray-size = 65%
    tray-spacing = 3px

    [module/date]
    type = internal/date
    interval = 1
    date = %d.%m %H:%M
    label = %date%
    label-foreground = ${"$"}{colors.accent}
  '';
  autostart = pkgs.writeShellScript "lite-openbox-autostart" ''
    ${pkgs.xorg.setxkbmap}/bin/setxkbmap -layout us,ru -option "" -option grp:alt_shift_toggle
    ${pkgs.feh}/bin/feh --no-fehbg --bg-fill "${pkgs.nixos-artwork.wallpapers.nineish-catppuccin-frappe.gnomeFilePath}"
    ${pkgs.xorg.xset}/bin/xset s off
    ${pkgs.xorg.xset}/bin/xset +dpms
    ${pkgs.xorg.xset}/bin/xset dpms 0 0 300
    ${pkgs.picom}/bin/picom --config /etc/xdg/lite-openbox/picom.conf &
    ${pkgs.polybar}/bin/polybar -c "${bar}" main &
    ${pkgs.dunst}/bin/dunst &
    ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1 &
  '';
in {
  services.xserver = {
    enable = true;
    xkb = { layout = "us,ru"; options = "grp:alt_shift_toggle"; };
    windowManager.openbox.enable = true;
    desktopManager.xterm.enable = false;
    displayManager.lightdm = {
      enable = true;
      autoLogin.timeout = 0;
    };
    displayManager.sessionCommands = ''
      ${pkgs.xsettingsd}/bin/xsettingsd -c /etc/xdg/lite-openbox/xsettingsd.conf &
      cfg="$HOME/.config/openbox"
      mkdir -p "$cfg"
      for item in rc.xml menu.xml autostart; do
        if [ -e "$cfg/$item" ] || [ -L "$cfg/$item" ]; then
          if [ ! -L "$cfg/$item" ] || [ "$(readlink "$cfg/$item")" != "/etc/xdg/lite-openbox/$item" ]; then
            mv "$cfg/$item" "$cfg/$item.before-lite-$(date +%s)"
          fi
        fi
        ln -sfn "/etc/xdg/lite-openbox/$item" "$cfg/$item"
      done
    '';
  };
  services.displayManager.defaultSession = "none+openbox";
  services.displayManager.autoLogin = { enable = true; user = "username"; };
  security.polkit.enable = true;
  services.gvfs.enable = true;
  services.udev.packages = [ pkgs.brightnessctl ];
  environment.pathsToLink = [ "/share" ];
  environment.systemPackages = with pkgs; [
    polybar rofi alacritty terminal thunar feh dunst brightnessctl brightnessWidget
    picom xsettingsd
    zenity networkmanager_dmenu networkmanagerapplet pavucontrol polkit_gnome
    kdePackages.breeze-icons hicolor-icon-theme gnome-themes-extra theme
  ];
  # Start the authentication agent exactly once from Openbox autostart.
  environment.etc."xdg/autostart/polkit-gnome-authentication-agent-1.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=PolicyKit Authentication Agent
    Hidden=true
  '';
  environment.etc."xdg/lite-openbox/rc.xml".source = rc;
  environment.etc."xdg/lite-openbox/menu.xml".source = menu;
  environment.etc."xdg/lite-openbox/autostart".source = autostart;
  environment.etc."xdg/lite-openbox/network.ini".text = ''
    [dmenu]
    dmenu_command = rofi -theme /etc/xdg/lite-openbox/rofi.rasi
    prompt = Сеть
    compact = True
    list_saved = True
    [dmenu_passphrase]
    obscure = True
    [editor]
    gui_if_available = True
    gui = nm-connection-editor
    terminal = lite-terminal
  '';
  environment.etc."xdg/lite-openbox/picom.conf".text = ''
    backend = "xrender";
    vsync = true;
    use-damage = true;
    unredir-if-possible = false;
    shadow = false;
    fading = false;
    blur-method = "none";
  '';
  environment.etc."xdg/lite-openbox/xsettingsd.conf".text = ''
    Net/ThemeName "Adwaita-dark"
    Net/IconThemeName "breeze-dark"
    Gtk/FontName "DejaVu Sans 10"
  '';
  environment.etc."xdg/lite-openbox/rofi.rasi".text = ''
    * {
      bg: #202223;
      fg: #cbd0c8;
      accent: #c8cb93;
      muted: #8a8d85;
      selection: #414a38;
      background: @bg;
      foreground: @fg;
      normal-background: @bg;
      normal-foreground: @fg;
      alternate-normal-background: @bg;
      alternate-normal-foreground: @fg;
      active-background: @bg;
      active-foreground: @accent;
      alternate-active-background: @bg;
      alternate-active-foreground: @accent;
      urgent-background: @bg;
      urgent-foreground: #d08782;
      alternate-urgent-background: @bg;
      alternate-urgent-foreground: #d08782;
      selected-normal-background: @selection;
      selected-normal-foreground: @accent;
      selected-active-background: @selection;
      selected-active-foreground: @accent;
      selected-urgent-background: @selection;
      selected-urgent-foreground: #d08782;
      background-color: transparent;
      text-color: @fg;
      font: "DejaVu Sans 10";
    }
    window { width: 420px; background-color: @bg; border: 1px; border-color: #45484a; border-radius: 6px; padding: 12px; }
    mainbox { spacing: 6px; }
    inputbar { background-color: #292b2d; border-radius: 3px; spacing: 8px; padding: 8px; }
    entry { placeholder: "Поиск"; placeholder-color: @muted; text-color: @fg; }
    prompt { text-color: @accent; }
    listview { lines: 9; spacing: 2px; scrollbar: false; border: 0; }
    element { padding: 6px; border: 0; border-radius: 3px; }
    element.normal.normal, element.alternate.normal { background-color: @bg; text-color: @fg; }
    element.normal.active, element.alternate.active { background-color: @bg; text-color: @accent; }
    element.normal.urgent, element.alternate.urgent { background-color: @bg; text-color: #d08782; }
    element.selected.normal, element.selected.active { background-color: @selection; text-color: @accent; }
    element.selected.urgent { background-color: @selection; text-color: #d08782; }
    element-text { background-color: inherit; text-color: inherit; }
    element-icon { size: 20px; background-color: inherit; }
    num-filtered-rows, num-rows, textbox-num-sep { text-color: @muted; }
    button { background-color: @bg; text-color: @fg; }
    button.selected { background-color: @selection; text-color: @accent; }
  '';
  environment.etc."xdg/alacritty/alacritty.toml".source = "/etc/xdg/lite-openbox/alacritty.toml";
  environment.etc."xdg/lite-openbox/alacritty.toml".text = ''
    [window]
    padding = { x = 8, y = 8 }
    decorations = "Full"
    [font]
    normal = { family = "DejaVu Sans Mono", style = "Book" }
    size = 10.0
    [colors.primary]
    background = "#202223"
    foreground = "#d9dcce"
    [colors.normal]
    black = "#242628"
    red = "#d08782"
    green = "#c8cb93"
    yellow = "#d4bc89"
    blue = "#90adca"
    magenta = "#b3a0c6"
    cyan = "#8cb6b0"
    white = "#d9dcce"
  '';
  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-icon-theme-name=breeze-dark
    gtk-font-name=DejaVu Sans 10
  '';
}
