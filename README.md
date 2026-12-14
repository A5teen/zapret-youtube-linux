# zapret-youtube-linux

Готовый пресет **zapret** для просмотра YouTube без VPN на Linux: установщик, systemd-служба, рабочие DPI-стратегии для `youtube.com` и `googlevideo.com`, автоматическая очистка блокирующих записей в `/etc/hosts`.

**English:** Ready-to-use zapret preset for YouTube without VPN on Linux (Fedora / Arch / CachyOS). It installs a systemd service, cleans blocking `/etc/hosts` entries, and uses working DPI strategies for `googlevideo.com`.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Почему видео YouTube может не работать

Частая причина: в `/etc/hosts` появляются строки вида

```text
0.0.0.0 rr3---sn-....googlevideo.com
```

Из-за них сайт YouTube и картинки открываются, а видео — нет: медиасерверы `googlevideo.com` резолвятся в `0.0.0.0`. Zapret обходит DPI, но не может исправить DNS/hosts — он получает уже готовый адрес. Установщик удаляет такие строки и делает резервную копию `/etc/hosts`.

Второй момент: для `youtube.com` и `googlevideo.com` могут требоваться разные DPI-стратегии. В этом проекте для `googlevideo.com` используется отдельное правило `multidisorder --split-pos=1,midsld`.

## Что делает установщик

- проверяет зависимости и при необходимости ставит их через `dnf`, `apt` или `pacman`;
- сохраняет существующий `/opt/zapret` в `/opt/zapret.bak-*`;
- копирует zapret в `/opt/zapret` и устанавливает `zapret.service`;
- устанавливает CLI `zapret-ctl` и файл версии;
- удаляет из `/etc/hosts` строки `0.0.0.0` для YouTube/googlevideo (с бэкапом);
- включает и запускает службу;
- проверяет доступность `https://www.youtube.com/`.

## Требования

- Linux x86_64 с systemd (проверено на Fedora 45; на Arch-based системах должно работать);
- glibc не старее 2.38;
- права root (`sudo`);
- пакеты: `nftables`, `libnetfilter_queue`, `libnfnetlink`, `libmnl`, `curl`.

`setup-dns.sh` — необязательный шаг, требует активного `systemd-resolved`.

## Установка

```bash
git clone https://github.com/A5teen/zapret-youtube-linux.git
cd zapret-youtube-linux
sudo ./install.sh
```

Если используете готовый архив из Releases — распакуйте его, зайдите в папку и выполните `sudo ./install.sh`.

После установки выключите VPN и перезапустите браузер.

## CLI

После установки доступна команда `zapret-ctl`.

```bash
zapret-ctl status
zapret-ctl start | stop | restart
zapret-ctl enable | disable
zapret-ctl logs [-f] [-n 100]
zapret-ctl test
zapret-ctl doctor
sudo zapret-ctl doctor --fix
zapret-ctl config
zapret-ctl config --dry-run
zapret-ctl profile list
zapret-ctl profile current
zapret-ctl profile show current
sudo zapret-ctl profile use upstream
sudo zapret-ctl tune
zapret-ctl version
```

`zapret-ctl status` показывает службу, `nfqws`, nftables, `/etc/hosts`, DNS, YouTube и VPN.

![Макет вывода zapret-ctl status](docs/images/zapret-ctl-status.png)

`zapret-ctl doctor` проверяет конфигурацию. `--fix` удаляет блокирующие записи из `/etc/hosts` с резервной копией, перезапускает `systemd-resolved` и службу. Без `--fix` диагностика ничего не меняет. Изменяющие команды требуют root.

`zapret-ctl config` — интерактивное меню: IPv6, автозапуск, DNS-over-TLS, Домены (просмотр, добавление, удаление, Discord), очистка `/etc/hosts`, проверка YouTube, просмотр настроек, выбор стратегии и подбор стратегии через blockcheck. `--dry-run` можно запускать без root: меню покажет, что было бы изменено, но ничего не применит.

![Макет меню zapret-ctl config](docs/images/zapret-ctl-config.png)

Профили стратегий лежат в `/opt/zapret/profiles`, активный — symlink `/opt/zapret/strategy.conf`. Есть `current`, `upstream` и `fake-ttl3`. Сменить можно через `zapret-ctl profile use <name>` или в меню `config` → `8) Стратегия`. После смены служба перезапускается.

`zapret-ctl tune` запускает `blockcheck.sh` в quick-режиме (останавливается на первой рабочей стратегии), показывает прогресс и сохраняет выбранную стратегию как профиль. Quick может занять десятки минут; `--full` включает полный standard-перебор, который может идти часами. Ctrl-C останавливает скан и разбирает уже найденное. `--from-log` разбирает и прерванные логи. Служба на время теста останавливается и затем возвращается.

## Документация

- [FAQ](docs/FAQ.md)
- [Конфигурация](docs/configuration.md)
- [Диагностика](docs/troubleshooting.md)
- [English README](README.en.md)

## Управление

Служба добавлена в автозапуск и стартует сама при загрузке.

```bash
systemctl status zapret      # статус
sudo systemctl stop zapret   # остановить
sudo systemctl start zapret  # запустить
sudo systemctl restart zapret
sudo systemctl disable zapret  # убрать из автозапуска
```

Остановка службы не удаляет zapret. После остановки YouTube может снова перестать работать, если провайдер блокирует трафик.

## Удаление

```bash
cd zapret-youtube-linux
sudo ./uninstall.sh
```

Скрипт остановит и отключит службу, удалит `/opt/zapret`, службу systemd, `zapret-ctl`, правила nftables и файл версии. Бэкапы `/etc/hosts.bak-zapret-*` и `/opt/zapret.bak-*` остаются.

Если включали DNS-over-TLS:

```bash
sudo ./setup-dns.sh --revert
```

## Совместимость

- **Fedora 45** — проверено, установка и удаление проходят цикл;
- **Arch Linux / CachyOS / Manjaro** — установщик поддерживает `pacman`; бинарники собраны под x86_64 и требуют glibc ≥ 2.38;

Если бинарник не запускается на другом дистрибутиве из-за glibc:

```bash
sudo /opt/zapret/install_bin.sh
sudo systemctl restart zapret
```

## DNS-over-TLS (опционально)

Если провайдер подменяет DNS или видео не грузится после установки:

```bash
sudo ./setup-dns.sh
```

Скрипт настраивает `1.1.1.1` / `9.9.9.9` через DoT и меняет DNS-настройки сохранённых подключений NetworkManager. Откат:

```bash
sudo ./setup-dns.sh --revert
```

## Добавить домен

Правила применяются к двум спискам:

- `/opt/zapret/ipset/zapret-hosts-user.txt`
- `/opt/zapret/ipset/zapret-hosts-googlevideo.txt`

```bash
echo 'example.com' | sudo tee -a /opt/zapret/ipset/zapret-hosts-user.txt
sudo systemctl restart zapret
```

## Диагностика

```bash
zapret-ctl doctor
sudo zapret-ctl doctor --fix
```

`./diagnose.sh` оставлен как обёртка над `zapret-ctl doctor`.

Или вручную:

```bash
systemctl status zapret
journalctl -u zapret -n 50 --no-pager
grep -Ei 'googlevideo|youtube|ytimg' /etc/hosts
```

## Структура проекта

```text
.
├── zapret-ctl                 # CLI: status, start/stop, doctor, test, logs
├── install.sh                 # установка
├── uninstall.sh               # удаление
├── setup-dns.sh               # опциональный DNS-over-TLS
├── diagnose.sh                # обёртка над zapret-ctl doctor
├── files/
│   ├── zapret/                # zapret + готовый конфиг + profiles/
│   └── zapret.service         # systemd-служба
├── docs/                      # FAQ, конфигурация, диагностика
├── dist/                      # архив для GitHub Releases
├── .github/workflows/         # CI и Release
├── README.en.md
├── LICENSE
├── NOTICE
└── README.md
```

## Ограничения

- Это **не VPN**: трафик не шифруется дополнительно, IP-адрес не скрывается.
- Zapret обходит DPI только для доменов из списков; это не универсальный обход блокировок.
- Стратегия может зависеть от провайдера и региона. Если у вас она не работает, запустите `blockcheck.sh` из zapret и подберите свою.
- Используйте на свой риск и соблюдайте законодательство своей страны.

## Лицензия и благодарности

Проект использует [zapret](https://github.com/bol-van/zapret) от **bol-van** (MIT License). Полный текст лицензии upstream — `files/zapret/docs/LICENSE.txt`.

Скрипты, конфигурация и документация этого репозитория распространяются по MIT License (см. `LICENSE`).

Это самостоятельный пресет/перепаковка, а не официальный проект bol-van. В документации upstream указано, что ветка zapret 1 считается EOL, а актуальная версия — [zapret2](https://github.com/bol-van/zapret2).
