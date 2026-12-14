{ pkgs, ... }:
let
  wallpaper = "${pkgs.lxqt.lxqt-wayland-session}/share/lxqt/wallpapers/origami-dark-labwc.png";
  # Migrate existing profiles once, without replacing other desktop settings.
  iconMigration = pkgs.writeShellScript "lite-icon-migration" ''
    cfg="''${XDG_CONFIG_HOME:-$HOME/.config}"
    marker="$cfg/lxqt/.lite-breeze-wallpaper-v2"
    [ ! -e "$marker" ] || exit 0
    setKey() {
      file="$1"
      section="$2"
      key="$3"
      value="$4"
      [ ! -e "$file" ] || [ -w "$file" ] || return 1
      mkdir -p "$(dirname "$file")"
      if [ ! -e "$file" ]; then
        printf '[%s]\n%s=%s\n' "$section" "$key" "$value" > "$file"
        return
      fi
      [ -e "$file.before-wallpaper-v2" ] || cp -p "$file" "$file.before-wallpaper-v2"
      tmp=$(mktemp) || return 1
      ${pkgs.gawk}/bin/awk -v section="$section" -v key="$key" -v value="$value" '
        /^\[/ {
          if (active && !written) { print key "=" value; written=1 }
          active=($0 == "[" section "]")
          if (active) found=1
        }
        active && $0 ~ ("^" key "[[:space:]]*=") {
          if (!written) { print key "=" value; written=1 }
          next
        }
        { print }
        END {
          if (!found) print "[" section "]"
          if (!written) print key "=" value
        }
      ' "$file" > "$tmp" && cat "$tmp" > "$file"
      rc=$?
      rm -f "$tmp"
      return "$rc"
    }
    # Only migrate existing files; fresh profiles use system defaults.
    if [ -f "$cfg/lxqt/lxqt.conf" ]; then
      setKey "$cfg/lxqt/lxqt.conf" General icon_theme breeze || exit 1
    fi
    for f in "$cfg"/pcmanfm-qt/*/settings.conf; do
      [ -f "$f" ] || continue
      setKey "$f" System FallbackIconThemeName breeze || exit 1
    done
    # Repair only a missing/unreadable wallpaper or a disabled background.
    f="$cfg/pcmanfm-qt/lxqt/settings.conf"
    oldWallpaper=$(${pkgs.gawk}/bin/awk '/^\[Desktop\]/{d=1;next} /^\[/{d=0} d && /^Wallpaper=/{sub(/^Wallpaper=/,"");print;exit}' "$f" 2>/dev/null)
    oldMode=$(${pkgs.gawk}/bin/awk '/^\[Desktop\]/{d=1;next} /^\[/{d=0} d && /^WallpaperMode=/{sub(/^WallpaperMode=/,"");print;exit}' "$f" 2>/dev/null)
    if [ ! -r "$oldWallpaper" ] || [ -z "$oldMode" ] || [ "$oldMode" = none ]; then
      setKey "$f" Desktop Wallpaper "/run/current-system/sw/share/lxqt/wallpapers/origami-dark-labwc.png" || exit 1
      setKey "$f" Desktop WallpaperMode zoom || exit 1
      setKey "$f" Desktop PerScreenWallpaper false || exit 1
    fi
    if [ -f "$cfg/gtk-3.0/settings.ini" ]; then
      setKey "$cfg/gtk-3.0/settings.ini" Settings gtk-icon-theme-name breeze || exit 1
    fi
    mkdir -p "$cfg/lxqt"
    touch "$marker"
  '';
  keyboardSetup = pkgs.writeShellScript "lite-labwc-keyboard" ''
    cfg="''${XDG_CONFIG_HOME:-$HOME/.config}/labwc"
    # Install the upstream LXQt/Labwc defaults first on a fresh profile.
    if [ ! -d "$cfg" ]; then
      mkdir -p "$(dirname "$cfg")"
      cp -a --no-preserve=mode "${pkgs.lxqt.lxqt-wayland-session}/share/lxqt/wayland/labwc" "$cfg" || exit 1
    fi
    envfile="$cfg/environment"
    tmp=$(mktemp) || exit 1
    if [ -f "$envfile" ]; then
      ${pkgs.gawk}/bin/awk '!/^[[:space:]]*(XKB_DEFAULT_LAYOUT|XKB_DEFAULT_OPTIONS|XKB_DEFAULT_VARIANT)[[:space:]]*=/' "$envfile" > "$tmp" || exit 1
    fi
    printf '%s\n' 'XKB_DEFAULT_LAYOUT=us,ru' 'XKB_DEFAULT_VARIANT=,' 'XKB_DEFAULT_OPTIONS=grp:alt_shift_toggle' >> "$tmp"
    if ! cmp -s "$tmp" "$envfile"; then
      if [ -f "$envfile" ] && [ ! -e "$envfile.before-lite-keyboard" ]; then
        cp -p "$envfile" "$envfile.before-lite-keyboard"
      fi
      if [ -L "$envfile" ]; then unlink "$envfile"; fi
      install -m 644 "$tmp" "$envfile"
    fi
    rm -f "$tmp"
  '';
  startWayland = pkgs.writeShellScript "start-lxqt-wayland-lite" ''
    export PATH="/run/current-system/sw/bin:$PATH"
    ${iconMigration}
    ${keyboardSetup}
    export XDG_CONFIG_DIRS="/etc/xdg:/run/current-system/sw/share''${XDG_CONFIG_DIRS:+:$XDG_CONFIG_DIRS}"
    export XDG_DATA_DIRS="/run/current-system/sw/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
    export XKB_DEFAULT_LAYOUT=us,ru
    export XKB_DEFAULT_VARIANT=,
    export XKB_DEFAULT_OPTIONS=grp:alt_shift_toggle
    export LANGUAGE=ru_RU:ru
    exec ${pkgs.lxqt.lxqt-wayland-session}/bin/startlxqtwayland
  '';
  waylandSession = pkgs.runCommand "lite-lxqt-wayland-session" {
    passthru.providedSessions = [ "lxqt-wayland" ];
  } ''
    mkdir -p "$out/share/wayland-sessions"
    cat > "$out/share/wayland-sessions/lxqt-wayland.desktop" <<EOF
    [Desktop Entry]
    Name=LXQt (Wayland)
    Comment=LXQt with Labwc
    Exec=${startWayland}
    Type=Application
    DesktopNames=LXQt
    EOF
  '';
in {
  # AppIndicator exposes a menu, not an Activate action. Keep other tray
  # applications' mouse behaviour unchanged.
  nixpkgs.overlays = [
    (final: prev: {
      lxqt = prev.lxqt.overrideScope (lxqtFinal: lxqtPrev: {
        lxqt-panel = lxqtPrev.lxqt-panel.overrideAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            substituteInPlace plugin-statusnotifier/statusnotifierbutton.cpp \
              --replace-fail 'if (event->button() == Qt::LeftButton)' 'if (event->button() == Qt::LeftButton && interface->id() != QStringLiteral("nm-applet"))' \
              --replace-fail 'else if (Qt::RightButton == event->button())' 'else if (Qt::RightButton == event->button() || (event->button() == Qt::LeftButton && interface->id() == QStringLiteral("nm-applet")))'
          '';
        });
      });
    })
  ];
  environment.etc."xdg/pcmanfm-qt/lxqt/settings.conf".text = ''
    [Desktop]
    Wallpaper=${wallpaper}
    WallpaperMode=zoom
    PerScreenWallpaper=false
    [System]
    FallbackIconThemeName=breeze
    Terminal=qterminal
  '';
  services.xserver.desktopManager.lxqt.enable = true;
  services.xserver.desktopManager.lxqt.iconThemePackage = pkgs.kdePackages.breeze-icons;
  services.xserver.displayManager.sessionCommands = ''
    ${iconMigration}
  '';

  environment.etc."xdg/lxqt/lxqt.conf".text = ''
    [General]
    theme=Clearlooks
    icon_theme=breeze
    single_click_activate=false
    tool_button_style=ToolButtonTextBesideIcon
    palette_override=true

    [Qt]
    font="Sans,11,-1,5,50,0,0,0,0,0"
    doubleClickInterval=400
    style=Fusion
    wheelScrollLines=3
  '';
  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-icon-theme-name=breeze
  '';
  services.xserver.desktopManager.xterm.enable = false;
  services.displayManager.defaultSession = "lxqt-wayland";
  services.displayManager.sessionPackages = [ waylandSession ];
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "${startWayland}";
        user = "username";
      };
      default_session = {
        command = "${pkgs.greetd}/bin/agreety --cmd ${startWayland}";
        user = "greeter";
      };
    };
  };
  programs.labwc.enable = true;
  hardware.graphics.enable = true;

  # System fallback used by startlxqtwayland.
  environment.etc."xdg/lxqt/session.conf".text = ''
    [General]
    compositor=labwc
  '';

  environment.sessionVariables.LANGUAGE = "ru_RU:ru";
  environment.sessionVariables.LC_MESSAGES = "ru_RU.UTF-8";

  environment.lxqt.excludePackages = with pkgs.lxqt; [
    lximage-qt
    lxqt-archiver
    screengrab
    pkgs.xscreensaver
  ];

  security.polkit.enable = true;
  services.udev.packages = [ pkgs.brightnessctl ];
  environment.systemPackages = with pkgs; [ networkmanagerapplet brightnessctl qt6.qttranslations swaybg swayidle wlopm wlr-randr ];

  environment.etc."xdg/autostart/nm-applet.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=NetworkManager
    Exec=${pkgs.networkmanagerapplet}/bin/nm-applet --indicator
    OnlyShowIn=LXQt;
    Terminal=false
    NoDisplay=true
  '';

  # The LXQt power daemon handles the lid independently of logind.
  environment.etc."xdg/lxqt/lxqt-powermanagement.conf".text = ''
    [General]
    enableLidWatcher=false
    enableIdlenessWatcher=false
    enableIdlenessBacklightWatcher=false
    enableBatteryWatcher=true
    showIcon=true
  '';
}
