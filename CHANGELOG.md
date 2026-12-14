# Changelog

## 2026-12-14-r7

- `zapret-ctl tune`: по умолчанию `SCANLEVEL=quick` (останов на первой рабочей стратегии); полный перебор — `--full`.
- Прогресс blockcheck и Ctrl-C с разбором уже найденных стратегий; служба возвращается сразу после скана.
- `--from-log` разбирает прерванные логи без `SUMMARY`/`COMMON`.
- Исправлен разбор `not working` / `working without bypass`.
- Документация обновлена.

## 2026-12-14-r6

- `zapret-ctl config`: пункт `9) Подобрать стратегию` запускает `tune` прямо из меню.
- `--dry-run` меню не запускает blockcheck.

## 2026-12-14-r5

- `zapret-ctl tune`: запускает `blockcheck.sh`, разбирает результаты, предлагает выбрать стратегию и сохраняет её как новый профиль.
- `tune --domains` и `tune --from-log`: свои домены и разбор готового лога.
- `tune` останавливает службу на время теста и восстанавливает её при выходе.
- Документация обновлена.

## 2026-12-14-r4

- `zapret-ctl`: определяет VPN-интерфейсы Happ/xray, sing-box, Clash/Mihomo и другие `*vpn*`.
- `zapret-ctl config`: интерактивное меню — IPv6, автозапуск, DNS-over-TLS, Домены (просмотр, добавление, удаление, Discord), очистка `/etc/hosts`, проверка YouTube, просмотр настроек, стратегия.
- Профили стратегий: `current`, `upstream`, `fake-ttl3`; активный профиль — symlink `/opt/zapret/strategy.conf`.
- `zapret-ctl profile list|current|show|use`.
- `install.sh` сохраняет выбранный профиль при обновлении.
- `install.sh` устанавливает `setup-dns.sh` в `/usr/local/lib/zapret-youtube/`.
- CI: workflow `shellcheck`, smoke-тест CLI, `SHA256SUMS` в релизе.
- Документация: `docs/FAQ.md`, `docs/configuration.md`, `docs/troubleshooting.md`, `README.en.md`, issue-шаблоны, `SECURITY.md`, `CONTRIBUTING.md`.

## 2026-12-14-r3

- Добавлен CLI `zapret-ctl`: `status`, `start`, `stop`, `restart`, `enable`, `disable`, `logs`, `test`, `doctor`, `doctor --fix`, `version`.
- `install.sh` устанавливает `zapret-ctl` в `/usr/local/bin` и файл версии в `/usr/local/lib/zapret-youtube/`.
- `uninstall.sh` удаляет CLI и файл версии.
- `diagnose.sh` стал обёрткой над `zapret-ctl doctor`.

## 2026-12-14

- Первый публичный релиз.
- Добавлен установщик с поддержкой `dnf`, `apt` и `pacman`.
- Добавлена отдельная DPI-стратегия для `googlevideo.com`: `multidisorder --split-pos=1,midsld`.
- Установщик удаляет блокирующие записи `0.0.0.0 …googlevideo.com` из `/etc/hosts` и сохраняет резервную копию.
- Добавлена systemd-служба `zapret.service`.
- Добавлены `uninstall.sh`, `setup-dns.sh` и `diagnose.sh`.
- Добавлена поддержка CachyOS/Arch через `pacman`.
