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
          if [ ! -f run-nixos.sh ]; then
            ${pkgs.zenity}/bin/zenity --error --text="Обновите репозиторий регистратора командой git pull."
            exit 1
          fi
          export ELCARD_NIXPKGS="${pkgs.path}"
          exec ${pkgs.bash}/bin/bash ./run-nixos.sh "$@"
        fi
      done
    done
    ${pkgs.zenity}/bin/zenity --error --text="Поместите репозиторий elcard-adc-linux в домашний каталог или папку загрузок, либо запустите bash run-nixos.sh из его каталога."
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
