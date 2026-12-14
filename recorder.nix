{ pkgs, ... }:
let
  launcher = pkgs.writeShellScriptBin "elcard-gui" ''
    set -euo pipefail
    export PATH="${pkgs.nix}/bin:${pkgs.coreutils}/bin:$PATH"
    logdir="''${XDG_STATE_HOME:-$HOME/.local/state}/elcard-recorder"
    mkdir -p "$logdir"
    log="$logdir/launch.log"
    downloads="$(${pkgs.xdg-user-dirs}/bin/xdg-user-dir DOWNLOAD || true)"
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
          printf 'Source: %s\nNixpkgs: %s\n' "$source" "$ELCARD_NIXPKGS" > "$log"
          ${pkgs.libnotify}/bin/notify-send "Регистратор E-502" "Подготовка программы. При необходимости Nix выполнит сборку." || true
          if ${pkgs.bash}/bin/bash ./run-nixos.sh "$@" 2>&1 | tee -a "$log"; then
            exit 0
          else
            ${pkgs.zenity}/bin/zenity --error --title="Регистратор E-502" --text="Не удалось запустить программу. Журнал: $log" || true
            ${pkgs.zenity}/bin/zenity --text-info --title="Журнал запуска E-502" --filename="$log" --width=720 --height=420 || true
            exit 1
          fi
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
