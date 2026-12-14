{ pkgs, ... }:
let
  theme = pkgs.writeTextDir "share/themes/Lite/openbox-3/themerc" ''
    border.width: 1
    padding.width: 6
    padding.height: 5
    window.active.border.color: #777777
    window.inactive.border.color: #454b55
    window.active.title.bg: Flat Solid
    window.active.title.bg.color: #383838
    window.inactive.title.bg: Flat Solid
    window.inactive.title.bg.color: #252525
    window.active.label.bg: Parentrelative
    window.inactive.label.bg: Parentrelative
    window.active.label.text.color: #f0f3f7
    window.inactive.label.text.color: #aab2bf
    window.active.button.unpressed.bg: Parentrelative
    window.active.button.unpressed.image.color: #eceff4
    window.inactive.button.unpressed.bg: Parentrelative
    window.inactive.button.unpressed.image.color: #aab2bf
    menu.items.bg: Flat Solid
    menu.items.bg.color: #252525
    menu.items.text.color: #eceff4
    menu.items.active.bg: Flat Solid
    menu.items.active.bg.color: #555555
    menu.items.active.text.color: #ffffff
    menu.title.bg: Flat Solid
    menu.title.bg.color: #383838
    menu.title.text.color: #ffffff
  '';
  gtk3 = pkgs.writeText "gtk-settings.ini" ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-icon-theme-name=Adwaita
    gtk-font-name=DejaVu Sans 10
    gtk-application-prefer-dark-theme=1
  '';
  gtk2 = pkgs.writeText "gtkrc" ''
    gtk-theme-name="Adwaita-dark"
    gtk-icon-theme-name="Adwaita"
    gtk-font-name="DejaVu Sans 10"
  '';
in {
  environment.systemPackages = [ pkgs.gnome-themes-extra pkgs.adwaita-icon-theme theme ];
  services.xserver.displayManager.sessionCommands = ''
    mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.themes"
    ln -sfn "${theme}/share/themes/Lite" "$HOME/.themes/Lite"
    ln -sfn "${gtk3}" "$HOME/.config/gtk-3.0/settings.ini"
    ln -sfn "${gtk2}" "$HOME/.gtkrc-2.0"
  '';
}
