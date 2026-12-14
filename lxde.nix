{ pkgs, ... }:
let
  brightness = pkgs.writeShellScriptBin "lxde-brightness" ''
    value=$(${pkgs.brightnessctl}/bin/brightnessctl -c backlight -m 2>/dev/null | cut -d, -f4 | tr -d '%')
    if [ -z "$value" ]; then
      ${pkgs.yad}/bin/yad --error --text="Регулировка яркости недоступна"
      exit 1
    fi
    level=$(${pkgs.yad}/bin/yad --scale --title="Яркость" --min-value=5 --max-value=100 --value="$value") || exit 0
    ${pkgs.brightnessctl}/bin/brightnessctl -c backlight set "$level%"
  '';
  brightnessDesktop = pkgs.makeDesktopItem {
    name = "lxde-brightness";
    desktopName = "Яркость экрана";
    exec = "${brightness}/bin/lxde-brightness";
    icon = "display-brightness";
    categories = [ "Settings" "HardwareSettings" ];
  };
  terminalDesktop = pkgs.makeDesktopItem {
    name = "lite-terminal";
    desktopName = "Терминал";
    exec = "${pkgs.lxterminal}/bin/lxterminal";
    icon = "utilities-terminal";
    categories = [ "System" "TerminalEmulator" ];
  };
  filesDesktop = pkgs.makeDesktopItem {
    name = "lite-files";
    desktopName = "Файлы";
    exec = "${pkgs.pcmanfm}/bin/pcmanfm";
    icon = "system-file-manager";
    categories = [ "System" "FileManager" ];
  };
  start = pkgs.writeShellScript "start-lxde" ''
    export XDG_CURRENT_DESKTOP=LXDE
    export XDG_SESSION_DESKTOP=LXDE
    export XDG_MENU_PREFIX=lxde-
    # Remove only symlinks made by the previous Nix-managed desktop profiles.
    for f in "$HOME/.config/openbox/rc.xml" "$HOME/.config/openbox/menu.xml" "$HOME/.config/openbox/autostart" "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.gtkrc-2.0"; do
      if [ -L "$f" ]; then
        case "$(readlink "$f")" in
          /nix/store/*-openbox-rc.xml|/nix/store/*-openbox-menu.xml|/nix/store/*-openbox-autostart|/nix/store/*-icewm-gtk*|/nix/store/*-gtk-settings.ini|/nix/store/*-gtkrc)
            unlink "$f";;
        esac
      fi
    done
    ${pkgs.xorg.xset}/bin/xset s off
    ${pkgs.xorg.xset}/bin/xset +dpms
    ${pkgs.xorg.xset}/bin/xset dpms 0 0 300
    # Refresh the old launcher configuration once; keep later user edits.
    panelDir="$HOME/.config/lxpanel/LXDE/panels"
    mkdir -p "$panelDir"
    if [ ! -e "$panelDir/.lite-launchers-v2" ]; then
      if [ -e "$panelDir/panel" ]; then
        cp -p "$panelDir/panel" "$panelDir/panel.before-lite-v2"
      fi
      if [ -L "$panelDir/panel" ]; then unlink "$panelDir/panel"; fi
      install -m 644 /etc/xdg/lxpanel/LXDE/panels/panel "$panelDir/panel" &&
        touch "$panelDir/.lite-launchers-v2"
    fi
    exec ${pkgs.lxsession}/bin/lxsession -s LXDE -e LXDE
  '';
in {
  services.xserver.desktopManager.xterm.enable = false;
  services.xserver.desktopManager.session = [{
    name = "lxde";
    bgSupport = true;
    start = ''
      ${start} &
      waitPID=$!
    '';
  }];
  services.displayManager.defaultSession = "lxde";
  security.polkit.enable = true;
  services.gvfs.enable = true;
  services.udev.packages = [ pkgs.brightnessctl ];
  environment.systemPackages = with pkgs; [
    lxsession lxpanel lxappearance lxrandr lxtask lxterminal lxmenu-data
    openbox pcmanfm networkmanagerapplet polkit_gnome
    adwaita-icon-theme hicolor-icon-theme gnome-themes-extra
    brightnessctl brightness brightnessDesktop terminalDesktop filesDesktop
  ];
  environment.etc."xdg/menus/lxde-applications.menu".source =
    "${pkgs.lxmenu-data}/etc/xdg/menus/lxde-applications.menu";
  environment.etc."xdg/lxsession/LXDE/desktop.conf".text = ''
    [Session]
    window_manager=openbox
    panel/command=
    desktop_manager/command=
    file_manager/command=pcmanfm
    file_manager/session=LXDE
    terminal_manager/command=lxterminal
    quit_manager/command=lxsession-logout
    xsettings_manager/command=build-in
    polkit/command=
    network_gui/command=
    disable_autostart=no

    [State]
    guess_default=false
    laptop_mode=yes

    [Dbus]
    lxde=true
    gnome=false

    [Environment]
    menu_prefix=lxde-
    toolkit_integration=gtk3

    [GTK]
    sNet/ThemeName=Adwaita
    sNet/IconThemeName=Adwaita
    sGtk/FontName=DejaVu Sans 10
  '';
  environment.etc."xdg/lxsession/LXDE/autostart".text = ''
    @${pkgs.lxpanel}/bin/lxpanel --profile LXDE
    @${pkgs.pcmanfm}/bin/pcmanfm --desktop --profile LXDE
    @${pkgs.networkmanagerapplet}/bin/nm-applet
  '';
  environment.etc."xdg/lxpanel/LXDE/panels/panel".text = ''
    Global {
      edge=bottom
      align=left
      margin=0
      widthtype=percent
      width=100
      height=32
      transparent=0
      setdocktype=1
      setpartialstrut=1
      autohide=0
      iconsize=24
    }
    Plugin {
      type=menu
      Config {
        system {
        }
        separator {
        }
        item {
          name=Выйти
          action=lxsession-logout
          image=system-log-out
        }
      }
    }
    Plugin {
      type=launchbar
      Config {
        Button {
          id=${filesDesktop}/share/applications/lite-files.desktop
        }
        Button {
          id=${terminalDesktop}/share/applications/lite-terminal.desktop
        }
        Button {
          id=${brightnessDesktop}/share/applications/lxde-brightness.desktop
        }
      }
    }
    Plugin {
      type=taskbar
      expand=1
      Config {
        ShowAllDesks=1
        ShowIcons=1
      }
    }
    Plugin {
      type=tray
    }
    Plugin {
      type=batt
    }
    Plugin {
      type=dclock
      Config {
        ClockFmt=%H:%M:%S
        TooltipFmt=%d.%m.%Y
      }
    }
  '';
}
