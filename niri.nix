{ pkgs, rice, ... }:
let
  footConfig = pkgs.writeText "lite-foot.ini" ''
    [main]
    font=JetBrainsMono Nerd Font:size=11
    pad=12x12
    initial-color-theme=dark

    [colors-dark]
    alpha=1.0
    background=1b2025
    foreground=dce2e8
    regular0=1b2025
    regular1=d98282
    regular2=a6c99b
    regular3=d4bc89
    regular4=95bce0
    regular5=bba8d6
    regular6=8cc4c5
    regular7=dce2e8
    bright0=69747f
    bright1=f2a2a2
    bright2=c1d9ad
    bright3=ebd3a1
    bright4=b4d5f3
    bright5=d5c2eb
    bright6=a8e0de
    bright7=f0f3f6
    selection-background=3e5265
    selection-foreground=f0f3f6

    [csd]
    preferred=client
    size=26
    color=ff30363b
    border-width=5
    border-color=ff30363b
    button-color=ffdce2e8
    double-click-to-maximize=yes
  '';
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
  # Upstream Dynamic Island theme; retain its actual CSS and palette.
  bar = pkgs.runCommand "lite-dynamic-island" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    mkdir -p "$out"
    cp "${rice}/config/waybar/themes/dynamic-island/style.css" "$out/style.css"
    cp "${rice}/config/waybar/colors.css" "$out/colors.css"
    python - "${rice}/config/waybar/themes/dynamic-island/config.jsonc" "$out/config.json" <<'PY'
    import json, sys
    source = open(sys.argv[1]).read()
    c = json.loads("\n".join(l for l in source.splitlines() if not l.lstrip().startswith("//")))
    c["modules-center"] = ["custom/launcher", "niri/workspaces", "clock", "network", "backlight", "battery", "niri/language"]
    c["custom/launcher"] = {"format": "󱄅", "on-click": "fuzzel --config /etc/xdg/lite-rice/fuzzel.ini", "tooltip": False}
    c["clock"]["format"] = "{:%d.%m | %H:%M:%S}"
    c["clock"]["interval"] = 1
    c["network"]["on-click"] = "networkmanager_dmenu --config /etc/xdg/lite-rice/network.ini"
    c["network"]["tooltip-format-disconnected"] = "Нет подключения — нажмите для выбора сети"
    c["network"]["on-click-right"] = "nm-connection-editor"
    c["battery"].pop("bat", None)
    c["battery"].pop("adapter", None)
    c["battery"]["format"] = "{icon} {capacity}%"
    c["battery"]["format-charging"] = "󰂄 {capacity}%"
    c["battery"]["format-plugged"] = "󰂄 {capacity}%"
    c["backlight"] = {"format": "󰃠 {percent}%", "tooltip-format": "Яркость {percent}% — нажмите для ползунка, прокрутка для регулировки", "on-click": "lite-brightness", "on-scroll-up": "brightnessctl -c backlight set +5%", "on-scroll-down": "brightnessctl -c backlight -n 1 set 5%-"}
    c["niri/language"] = {"format": "{}", "format-en": "EN", "format-ru": "RU"}
    json.dump(c, open(sys.argv[2], "w"), ensure_ascii=False)
    PY
    chmod u+w "$out/style.css"
    cat >> "$out/style.css" <<'CSS'
    #custom-launcher, #backlight, #language { padding: 0 8px; color: @on_surface; }
    CSS
  '';
  config = pkgs.writeText "lite-niri.kdl" ''
    input {
      keyboard {
        xkb {
          layout "us,ru"
          options "grp:alt_shift_toggle"
        }
      }
      touchpad {
        tap
        natural-scroll
      }
    }
    layout {
      gaps 9
      background-color "transparent"
      default-column-width { proportion 0.5; }
      focus-ring {
        width 2
        active-color "#95cdf7"
        inactive-color "#313539"
      }
    }
    window-rule {
      geometry-corner-radius 13
      clip-to-geometry true
    }
    window-rule {
      match app-id=r#"(?i)zenity|nm-connection-editor"#
      match title="^Яркость экрана$"
      open-floating true
    }
    hotkey-overlay { skip-at-startup; }
    spawn-at-startup "${pkgs.waybar}/bin/waybar" "-c" "${bar}/config.json" "-s" "${bar}/style.css"
    spawn-at-startup "${pkgs.swaybg}/bin/swaybg" "-c" "#30363b"
    spawn-at-startup "${pkgs.mako}/bin/mako" "--config" "/etc/xdg/lite-rice/mako"
    spawn-at-startup "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
    spawn-at-startup "${pkgs.swayidle}/bin/swayidle" "-w" "timeout" "300" "niri msg action power-off-monitors"
    binds {
      Mod+Return { spawn "foot" "--config" "/etc/xdg/lite-rice/foot.ini"; }
      Mod+E { spawn "thunar"; }
      Mod+Space { spawn "fuzzel" "--config" "/etc/xdg/lite-rice/fuzzel.ini"; }
      Mod+Q { close-window; }
      Mod+O { toggle-overview; }
      Mod+WheelScrollUp cooldown-ms=150 { focus-column-left; }
      Mod+WheelScrollDown cooldown-ms=150 { focus-column-right; }
      Mod+WheelScrollLeft cooldown-ms=150 { focus-column-left; }
      Mod+WheelScrollRight cooldown-ms=150 { focus-column-right; }
      Mod+Ctrl+WheelScrollUp cooldown-ms=150 { focus-workspace-up; }
      Mod+Ctrl+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
      Mod+F { maximize-column; }
      Mod+Shift+F { fullscreen-window; }
      Mod+V { toggle-window-floating; }
      Mod+Left { focus-column-left; }
      Mod+Right { focus-column-right; }
      Mod+Up { focus-window-up; }
      Mod+Down { focus-window-down; }
      Mod+Shift+Left { move-column-left; }
      Mod+Shift+Right { move-column-right; }
      Mod+1 { focus-workspace 1; }
      Mod+2 { focus-workspace 2; }
      Mod+3 { focus-workspace 3; }
      Mod+Shift+E { quit; }
      Mod+Shift+Slash { show-hotkey-overlay; }
      XF86MonBrightnessUp { spawn "brightnessctl" "-c" "backlight" "set" "+5%"; }
      XF86MonBrightnessDown { spawn "brightnessctl" "-c" "backlight" "-n" "1" "set" "5%-"; }
    }
  '';
  start = pkgs.writeShellScript "lite-start-niri" ''
    export PATH="/run/current-system/sw/bin:$PATH"
    export NIRI_CONFIG="${config}"
    export LANGUAGE=ru_RU:ru
    export GTK_ICON_THEME=breeze
    exec ${pkgs.niri}/bin/niri-session
  '';
in {
  programs.niri.enable = true;
  programs.niri.useNautilus = false;
  hardware.graphics.enable = true;
  security.polkit.enable = true;
  services.gvfs.enable = true;
  services.udev.packages = [ pkgs.brightnessctl ];
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = { command = "${start}"; user = "username"; };
      default_session = { command = "${pkgs.greetd}/bin/agreety --cmd ${start}"; user = "greeter"; };
    };
  };
  environment.systemPackages = with pkgs; [
    waybar foot fuzzel mako swaybg swayidle brightnessctl brightnessWidget
    networkmanager_dmenu zenity libnotify
    thunar networkmanagerapplet polkit_gnome kdePackages.breeze-icons
    hicolor-icon-theme gnome-themes-extra
  ];
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono noto-fonts ];
  environment.etc."xdg/lite-rice/fuzzel.ini".source = "${rice}/config/fuzzel/fuzzel.ini";
  environment.etc."xdg/lite-rice/foot.ini".source = footConfig;
  environment.etc."xdg/foot/foot.ini".source = footConfig;
  environment.etc."xdg/lite-rice/network.ini".text = ''
    [dmenu]
    dmenu_command = fuzzel --config /etc/xdg/lite-rice/fuzzel.ini
    prompt = Сеть
    compact = True
    highlight = False
    wifi_chars = ▂▄▆█
    list_saved = True

    [dmenu_passphrase]
    obscure = True

    [editor]
    terminal = foot --config /etc/xdg/lite-rice/foot.ini
    gui_if_available = True
    gui = nm-connection-editor

    [nmdm]
    show_notifications = True
    rescan_delay = 3
  '';
  environment.etc."xdg/lite-rice/mako".source = "${rice}/config/mako/config";
  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-icon-theme-name=breeze
  '';
  environment.sessionVariables.LANGUAGE = "ru_RU:ru";
}
