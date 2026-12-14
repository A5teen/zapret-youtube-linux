# Конфигурация

Основные файлы:

- `/opt/zapret/config` — настройки zapret;
- `/etc/zapret-youtube` не используется, если не создавался вручную;
- `/opt/zapret/profiles/` — профили стратегий;
- `/opt/zapret/strategy.conf` — symlink на активный профиль;
- `/opt/zapret/ipset/zapret-hosts-user.txt` — основной список доменов;
- `/opt/zapret/ipset/zapret-hosts-googlevideo.txt` — список для отдельной стратегии googlevideo;
- `/usr/local/lib/zapret-youtube/VERSION` — версия пакета.

## Интерактивное меню

```bash
sudo zapret-ctl config
```

Пункты меню:

1. IPv6 — переключает `DISABLE_IPV6`.
2. Автозапуск — `systemctl enable/disable`.
3. DNS-over-TLS — включение/выключение через `setup-dns.sh`.
4. Домены — просмотр, добавление, удаление, переключение Discord.
5. Очистка `/etc/hosts` — удаление блокирующих `0.0.0.0`-записей.
6. Проверка YouTube.
7. Просмотр настроек.
8. Стратегия — выбор профиля.
9. Подобрать стратегию — запуск blockcheck (аналог `zapret-ctl tune`).

`zapret-ctl config --dry-run` показывает, что было бы изменено, и ничего не применяет. Можно запускать без root.

Изменения в меню применяются сразу: при изменении IPv6, доменов или профиля служба перезапускается.

## IPv6

В `/opt/zapret/config`:

```sh
DISABLE_IPV6=0
```

- `0` — правила создаются для IPv4 и IPv6;
- `1` — только IPv4.

После изменения:

```bash
sudo zapret-ctl restart
```

## Домены

Основной список:

```bash
cat /opt/zapret/ipset/zapret-hosts-user.txt
```

Добавить домен:

```bash
echo 'example.com' | sudo tee -a /opt/zapret/ipset/zapret-hosts-user.txt
sudo zapret-ctl restart
```

Удалить домен:

```bash
sudo sed -i '/^example\.com$/d' /opt/zapret/ipset/zapret-hosts-user.txt
sudo zapret-ctl restart
```

Поддомены перечислять не нужно: `example.com` покрывает `www.example.com` и другие поддомены.

## Профили стратегий

Профиль — файл `/opt/zapret/profiles/<name>.conf` с переменной `NFQWS_OPT`.
Остальные параметры zapret остаются в `/opt/zapret/config`.

Просмотр:

```bash
zapret-ctl profile list
zapret-ctl profile current
zapret-ctl profile show current
```

Переключение:

```bash
sudo zapret-ctl profile use upstream
sudo zapret-ctl profile use current
```

Активный профиль хранится как symlink:

```bash
readlink /opt/zapret/strategy.conf
# profiles/current.conf
```

При обновлении пакета через `install.sh` выбранный профиль сохраняется.

### Свой профиль

Создайте файл:

```bash
sudo nano /opt/zapret/profiles/my.conf
```

Пример содержимого:

```sh
NFQWS_OPT="
--filter-tcp=80 --dpi-desync=fake,multisplit --dpi-desync-split-pos=method+2 --dpi-desync-fooling=md5sig <HOSTLIST> --new
--filter-tcp=443 --dpi-desync=fake,multidisorder --dpi-desync-split-pos=1,midsld --dpi-desync-fooling=badseq,md5sig <HOSTLIST> --new
--filter-udp=443 --dpi-desync=fake --dpi-desync-repeats=6 <HOSTLIST_NOAUTO>
"
```

Применить:

```bash
sudo zapret-ctl profile use my
```

Можно экспериментировать, но после смены проверяйте `zapret-ctl status` и `zapret-ctl test`. Если что-то сломалось — вернитесь:

```bash
sudo zapret-ctl profile use current
```

## Подбор стратегии

```bash
sudo zapret-ctl tune
```

Команда:

1. останавливает zapret;
2. запускает `blockcheck.sh` в quick-режиме (BATCH) для доменов `www.youtube.com` и `redirector.googlevideo.com`;
3. показывает прогресс;
4. показывает найденные `nfqws`-стратегии для TLS;
5. предлагает выбрать одну и имя профиля;
6. сохраняет профиль в `/opt/zapret/profiles/`;
7. по желанию активирует его и запускает службу.

Quick-режим останавливается на первой рабочей стратегии, но всё равно может занять десятки минут. Полный перебор — `--full` (standard) — может идти часами. Ctrl-C останавливает скан; уже найденные стратегии разбираются, служба возвращается.

Свои домены:

```bash
sudo zapret-ctl tune --domains "www.youtube.com redirector.googlevideo.com"
```

Разбор уже готового лога blockcheck, в том числе прерванного:

```bash
sudo zapret-ctl tune --from-log /tmp/zapret-tune-...log
```

После подбора проверьте `zapret-ctl status` и откройте YouTube. Если новый профиль не подошёл:

```bash
sudo zapret-ctl profile use current
```

## DNS-over-TLS

Настройка через `setup-dns.sh`:

```bash
sudo /usr/local/lib/zapret-youtube/setup-dns.sh
```

или из распакованного пакета:

```bash
sudo ./setup-dns.sh
```

Он создаёт `/etc/systemd/resolved.conf.d/99-zapret-dot.conf` и меняет DNS-настройки NetworkManager. Откат:

```bash
sudo /usr/local/lib/zapret-youtube/setup-dns.sh --revert
```

Меню `zapret-ctl config` → `3) DNS-over-TLS` делает то же самое, но с подтверждением и возможностью `--dry-run`.

## Автозапуск

```bash
sudo zapret-ctl enable
sudo zapret-ctl disable
```

Это включение/выключение автозапуска. Остановка службы — отдельно:

```bash
sudo zapret-ctl stop
```
