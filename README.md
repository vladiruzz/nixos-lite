# NixOS Lite

Минимальный рабочий стол Openbox + компоненты LXDE, LightDM, Btrfs (LZO), без ZRAM. Без браузера, офисного пакета и композитора. Для x86_64.

## Подготовка

Для существующей NixOS скопируйте hardware-configuration.nix из /etc/nixos, а в boot.nix перенесите действующие настройки загрузчика. Для новой установки используйте nixos-generate-config после ручной подготовки и монтирования разделов. Пример boot.nix.example предназначен только для UEFI. Укажите имя пользователя и сохраните исходный system.stateVersion при миграции.

## Файловая система

Перед генерацией аппаратной конфигурации подготовьте Btrfs с подтомами `@`, `@home`, `@nix`, `@log` и смонтируйте их соответственно в /mnt, /mnt/home, /mnt/nix, /mnt/var/log. Для существующей системы убедитесь, что все четыре точки монтирования описаны в hardware-configuration.nix; не преобразовывайте файловую систему без резервной копии. Модуль btrfs.nix добавляет compress=lzo,noatime. Для SSD можно добавить services.fstrim.enable = true; в boot.nix. Дисковый swap определяется аппаратной конфигурацией.

Создайте ~/.config/openbox/autostart:

```sh
lxpanel &
pcmanfm --desktop &
nm-applet &
```

## Проверка

```sh
nix flake lock path:.
nix build 'path:.#nixosConfigurations.lite.config.system.build.toplevel'
sudo nixos-rebuild test --flake 'path:.#lite'
```

После проверки можно использовать switch вместо test. Для новой установки используйте nixos-install --flake 'path:.#lite' из подготовленного каталога на целевом диске и задайте пароль пользователя через nixos-enter.

Аппаратные файлы не публикуются. Сборка не проверена на реальном ноутбуке.
