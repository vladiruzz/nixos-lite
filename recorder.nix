{ pkgs, ... }:
let
  launcher = pkgs.writeShellScriptBin "elcard-gui" ''
    set -eu
    downloads="$(${pkgs.xdg-user-dirs}/bin/xdg-user-dir DOWNLOAD)"
    for folder in "$HOME" "$downloads" "$HOME/Загрузки" "$HOME/Downloads"; do
      for name in elcard-adc-linux elcard-adc-linux-main elcard-adc-linux-master; do
        source="$folder/$name"
        if [ -f "$source/flake.nix" ] && [ -f "$source/CMakeLists.txt" ]; then
          cd "$source"
          exec ${pkgs.nix}/bin/nix run . -- "$@"
        fi
      done
    done
    ${pkgs.zenity}/bin/zenity --error --text="Поместите репозиторий elcard-adc-linux в домашний каталог или папку загрузок, либо запустите nix run . из его каталога."
    exit 1
  '';
  desktop = pkgs.makeDesktopItem {
    name = "elcard-recorder";
    desktopName = "Регистратор E-502";
    comment = "Регистрация сейсмических данных";
    exec = "${launcher}/bin/elcard-gui";
    icon = "utilities-system-monitor";
    terminal = false;
    categories = [ "Science" "Utility" ];
  };
in {
  environment.systemPackages = [ launcher desktop pkgs.xdg-user-dirs ];
}
