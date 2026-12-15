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
      [ -n "$folder" ] || continue
      for name in elcard-adc-linux elcard-adc-linux-main elcard-adc-linux-master; do
        source="$folder/$name"
        if [ -f "$source/flake.nix" ] && [ -f "$source/CMakeLists.txt" ]; then
          cd "$source"
          source="$(pwd -P)"
          systemPkgs="${pkgs.path}"
          result="$source/result-native-openzl"
          stamp="$logdir/build-key"
          printf 'Source: %s\nSystem nixpkgs: %s\n' "$source" "$systemPkgs" > "$log"

          # Nix Git flakes use tracked files. Include the commit and any
          # uncommitted tracked changes, not recordings or result symlinks.
          # The installed system's nixpkgs path is part of the key.
          buildKey=""
          if [ "$(${pkgs.git}/bin/git rev-parse --show-toplevel 2>/dev/null || true)" = "$source" ]; then
            if fingerprint="$(
              {
                printf '%s\n' "$source" "$systemPkgs" "recorder-with-openzl" "launcher-cache-v1" &&
                ${pkgs.git}/bin/git rev-parse HEAD &&
                ${pkgs.git}/bin/git diff --no-ext-diff --no-textconv --binary HEAD --
              } | sha256sum
            )"; then
              buildKey="$fingerprint"
            fi
          fi

          launchError() {
            ${pkgs.zenity}/bin/zenity --error --title="Регистратор E-502" --text="Не удалось запустить программу. Журнал: $log" || true
            ${pkgs.zenity}/bin/zenity --text-info --title="Журнал запуска E-502" --filename="$log" --width=720 --height=420 || true
            exit 1
          }

          target="$(readlink -f "$result" 2>/dev/null || true)"
          if [ -n "$buildKey" ] && [ -x "$result/bin/elcard-gui" ] &&
             [ -x "$result/bin/zli" ] && [ -n "$target" ] &&
             [ "$(cat "$stamp" 2>/dev/null || true)" = "$buildKey $target" ]; then
            printf 'Cache hit: %s\nStarting without Nix evaluation or build.\n' "$target" | tee -a "$log"
          else
            printf 'Cache miss: checking/building recorder with system nixpkgs.\n' | tee -a "$log"
            ${pkgs.libnotify}/bin/notify-send "Регистратор E-502" "Подготовка регистратора с OpenZL и системными библиотеками." || true
            if ! ${pkgs.nix}/bin/nix build .#recorder-with-openzl --no-write-lock-file \
                --override-input nixpkgs "path:$systemPkgs" \
                --out-link "$result" --max-jobs 1 --cores 2 2>&1 | tee -a "$log"; then
              launchError
            fi
            if [ -n "$buildKey" ]; then
              tmpStamp="$(mktemp "$logdir/build-key.XXXXXX")"
              printf '%s %s\n' "$buildKey" "$(readlink -f "$result")" > "$tmpStamp"
              mv -f "$tmpStamp" "$stamp"
            fi
          fi
          if "$result/bin/elcard-gui" "$@" 2>&1 | tee -a "$log"; then
            exit 0
          else
            launchError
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
