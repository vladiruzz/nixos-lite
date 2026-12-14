{ pkgs, lib, ... }:
{
  imports = [ ./hardware-configuration.nix ./grub.nix ./desktop.nix ./labwc.nix ];
  services.fstrim.enable = true;
  networking.hostName = "lite";
  networking.networkmanager.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.substituters = [ "https://mirrors.ustc.edu.cn/nix-channels/store" "https://cache.nixos.org" ];
  nix.settings.trusted-public-keys = [ "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" ];
  time.timeZone = "Asia/Bishkek";
  i18n.defaultLocale = "ru_RU.UTF-8";
  services.xserver = {
    enable = true;
    xkb = { layout = "us,ru"; options = "grp:alt_shift_toggle"; };
    displayManager.lightdm.enable = true;
    windowManager.openbox.enable = true;
  };
  services.libinput.enable = true;
  services.upower.enable = true;
  services.udisks2.enable = true;
  security.rtkit.enable = true;
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  zramSwap.enable = false;
  powerManagement.enable = true;
  services.timesyncd.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };
  users.users.username = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };
  environment.systemPackages = with pkgs; [ git nano htop lxterminal pcmanfm openbox networkmanagerapplet ];
  fonts.packages = with pkgs; [ dejavu_fonts liberation_ttf ];
  documentation.nixos.enable = false;
  documentation.info.enable = false;
  system.stateVersion = "26.11";
}
