# Changelog

## 2026-12-14

- Первый публичный релиз.
- Добавлен установщик с поддержкой `dnf`, `apt` и `pacman`.
- Добавлена отдельная DPI-стратегия для `googlevideo.com`: `multidisorder --split-pos=1,midsld`.
- Установщик удаляет блокирующие записи `0.0.0.0 …googlevideo.com` из `/etc/hosts` и сохраняет резервную копию.
- Добавлена systemd-служба `zapret.service`.
- Добавлены `uninstall.sh`, `setup-dns.sh` и `diagnose.sh`.
- Добавлена поддержка CachyOS/Arch через `pacman`.
