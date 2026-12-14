{ pkgs, rice, ... }:
let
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
    c["network"]["on-click"] = "foot --config /etc/xdg/lite-rice/foot.ini nmtui"
    c["network"]["tooltip-format-disconnected"] = "Нет подключения"
    c["network"]["on-click-right"] = "nm-connection-editor"
    c["battery"].pop("bat", None)
    c["battery"].pop("adapter", None)
    c["battery"]["format"] = "{icon} {capacity}%"
    c["battery"]["format-charging"] = "󰂄 {capacity}%"
    c["battery"]["format-plugged"] = "󰂄 {capacity}%"
    c["backlight"] = {"format": "󰃠 {percent}%", "on-scroll-up": "brightnessctl -c backlight set +5%", "on-scroll-down": "brightnessctl -c backlight -n 1 set 5%-"}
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
    waybar foot fuzzel mako swaybg swayidle brightnessctl
    thunar networkmanagerapplet polkit_gnome kdePackages.breeze-icons
    hicolor-icon-theme gnome-themes-extra
  ];
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono noto-fonts ];
  environment.etc."xdg/lite-rice/fuzzel.ini".source = "${rice}/config/fuzzel/fuzzel.ini";
  environment.etc."xdg/lite-rice/foot.ini".text = ''
    [main]
    font=JetBrainsMono Nerd Font:size=11
    pad=12x12
    include=${rice}/config/foot/rice-theme.ini
  '';
  environment.etc."xdg/lite-rice/mako".source = "${rice}/config/mako/config";
  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-icon-theme-name=breeze
  '';
  environment.sessionVariables.LANGUAGE = "ru_RU:ru";
}
