{ pkgs, ... }:
let
  startWayland = pkgs.writeShellScript "start-lxqt-wayland-lite" ''
    export XDG_CONFIG_DIRS="/etc/xdg:/run/current-system/sw/share''${XDG_CONFIG_DIRS:+:$XDG_CONFIG_DIRS}"
    export XDG_DATA_DIRS="/run/current-system/sw/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
    export XKB_DEFAULT_LAYOUT=us,ru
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
  services.xserver.desktopManager.lxqt.enable = true;
  services.xserver.desktopManager.xterm.enable = false;
  services.displayManager.defaultSession = "lxqt-wayland";
  services.displayManager.sessionPackages = [ waylandSession ];
  services.displayManager.sddm.enable = true;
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
    Exec=${pkgs.networkmanagerapplet}/bin/nm-applet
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
