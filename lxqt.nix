{ pkgs, ... }:
{
  services.xserver.desktopManager.lxqt.enable = true;
  services.xserver.desktopManager.xterm.enable = false;
  services.displayManager.defaultSession = "lxqt";

  environment.lxqt.excludePackages = with pkgs.lxqt; [
    lximage-qt
    lxqt-archiver
    screengrab
    pkgs.xscreensaver
  ];

  security.polkit.enable = true;
  services.udev.packages = [ pkgs.brightnessctl ];
  environment.systemPackages = with pkgs; [ networkmanagerapplet brightnessctl ];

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
