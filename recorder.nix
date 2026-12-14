{ pkgs, ... }:
let
  installer = pkgs.writeShellScriptBin "install-recorder" ''
    set -eu
    if [ "$(id -u)" -eq 0 ]; then
      echo "Запустите install-recorder от обычного пользователя, без sudo." >&2
      exit 1
    fi
    if [ "$#" -gt 1 ]; then
      echo "Использование: install-recorder [путь к репозиторию]" >&2
      exit 1
    fi
    source="''${1:-}"
    if [ -z "$source" ]; then
      downloads=""
      if command -v xdg-user-dir >/dev/null 2>&1; then
        downloads="$(xdg-user-dir DOWNLOAD)"
      fi
      for folder in "$downloads" "$HOME/Загрузки" "$HOME/Downloads"; do
        [ -n "$folder" ] || continue
        for name in elcard-adc-linux elcard-adc-linux-main elcard-adc-linux-master; do
          if [ -f "$folder/$name/flake.nix" ] && [ -f "$folder/$name/CMakeLists.txt" ]; then
            source="$folder/$name"
            break 2
          fi
        done
      done
    fi
    if [ -z "$source" ] || [ ! -f "$source/flake.nix" ] || [ ! -f "$source/flake.lock" ] || [ ! -f "$source/CMakeLists.txt" ]; then
      echo "Репозиторий не найден. Укажите путь: install-recorder /путь/к/elcard-adc-linux" >&2
      exit 1
    fi
    export ELCARD_SOURCE="$(realpath "$source")"
    target="$HOME/.local/share/elcard-recorder"
    mkdir -p "$target"
    ${pkgs.nix}/bin/nix build --impure --file ${./recorder-package.nix} \
      --max-jobs 1 --cores 2 --print-build-logs --out-link "$target/result"
    printf '\nРегистратор установлен. Запуск: elcard-gui\n'
  '';
  launcher = pkgs.writeShellScriptBin "elcard-gui" ''
    app="$HOME/.local/share/elcard-recorder/result/bin/elcard-gui"
    if [ ! -x "$app" ]; then
      if [ -n "''${DISPLAY:-}''${WAYLAND_DISPLAY:-}" ]; then
        ${pkgs.zenity}/bin/zenity --error --text="Регистратор ещё не собран. Откройте терминал и выполните install-recorder без sudo."
      else
        echo "Сначала выполните install-recorder без sudo." >&2
      fi
      exit 1
    fi
    exec "$app" "$@"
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
  environment.systemPackages = [ installer launcher desktop pkgs.xdg-user-dirs ];
}
