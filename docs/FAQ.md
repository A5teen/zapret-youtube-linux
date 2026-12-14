# FAQ

## Установщик задаёт вопросы?

Сейчас `install.sh` неинтерактивный: вопросов про IPv6, Wi-Fi/кабель, DNS или VPN нет. Он только запросит пароль `sudo`, а зависимости поставит с `-y`/`--noconfirm`.

Интерактивная настройка уже есть в `zapret-ctl config` — её можно запускать после установки. Интерактивный `install.sh --interactive` пока не реализован.

## Почему сайт YouTube открывается, а видео нет?

Самая частая причина — записи вида

```text
0.0.0.0 rr3---sn-....googlevideo.com
```

в `/etc/hosts`. Тогда медиасерверы `googlevideo.com` резолвятся в `0.0.0.0`.

Проверить:

```bash
grep -Ei 'googlevideo|youtube|ytimg' /etc/hosts
sudo zapret-ctl doctor --fix
```

`doctor --fix` удалит такие строки с резервной копией и перезапустит `systemd-resolved`.

Если hosts чистые — попробуйте другой профиль стратегии:

```bash
sudo zapret-ctl profile use upstream
sudo zapret-ctl test
```

## Нужен ли IPv6?

По умолчанию IPv6 включён (`DISABLE_IPV6=0`). Это нормально, если провайдер выдаёт IPv6. Если IPv6 сломан или мешает, выключите:

```bash
sudo zapret-ctl config
# → 1) IPv6
```

или вручную:

```bash
sudo sed -i 's/^DISABLE_IPV6=0/DISABLE_IPV6=1/' /opt/zapret/config
sudo zapret-ctl restart
```

## Правила применяются к Wi-Fi или кабелю?

На обычном ПК — ко всем интерфейсам сразу. Установщик не спрашивает Wi-Fi/кабель и не задаёт `IFACE_LAN`/`IFACE_WAN`.

Выбор конкретного интерфейса нужен для роутеров и машин с несколькими WAN. Пока в проекте это не реализовано.

## Я включаю VPN. Что будет?

Установщик VPN не спрашивает и не выключает. Если VPN активен, проверки YouTube идут через VPN, а не через zapret.

`zapret-ctl status` и `zapret-ctl doctor` показывают VPN-интерфейсы (Happ, xray, `tun*`, `wg*`, `tailscale*` и т.д.).

Чтобы проверить именно zapret, VPN нужно отключить.

## Как добавить свой домен?

Через меню:

```bash
sudo zapret-ctl config
# → 4) Домены → 3) Добавить домен
```

Или вручную:

```bash
echo 'example.com' | sudo tee -a /opt/zapret/ipset/zapret-hosts-user.txt
sudo zapret-ctl restart
```

Свои домены попадают в общий список `zapret-hosts-user.txt`. Специальный список `zapret-hosts-googlevideo.txt` используется для отдельной стратегии YouTube/googlevideo.

## Что такое профили стратегий?

У разных провайдеров разное DPI. Профиль — это набор параметров `NFQWS_OPT` для обхода DPI.

Профили лежат в `/opt/zapret/profiles`, активный — symlink `/opt/zapret/strategy.conf`.

```bash
zapret-ctl profile list
zapret-ctl profile current
zapret-ctl profile show current
sudo zapret-ctl profile use upstream
```

Сейчас есть:

- `current` — рабочая стратегия для YouTube/googlevideo;
- `upstream` — стратегия по умолчанию из zapret;
- `fake-ttl3` — альтернатива с fake/TTL=3.

После смены профиля служба перезапускается. Если профиль не подошёл, вернитесь на `current`.

## Как подобрать стратегию под себя?

Если ни один из готовых профилей не работает:

1. Убедитесь, что VPN выключен.
2. Запустите:

   ```bash
   sudo zapret-ctl tune
   ```

   Или из меню: `sudo zapret-ctl config` → `9) Подобрать стратегию`.

   Команда остановит zapret, запустит `blockcheck.sh` в quick-режиме для `www.youtube.com` и `redirector.googlevideo.com`, покажет прогресс и рабочие стратегии, предложит сохранить выбранную как новый профиль. Quick может занять десятки минут; `--full` запускает полный перебор (может идти часами). Ctrl-C останавливает скан и разбирает найденное; интернет на время теста может прерываться.

3. Можно указать свои домены:

   ```bash
   sudo zapret-ctl tune --domains "www.youtube.com redirector.googlevideo.com"
   ```

   Или разобрать уже готовый (в том числе прерванный) лог blockcheck:

   ```bash
   sudo zapret-ctl tune --from-log /path/to/blockcheck.log
   ```

4. После активации проверьте YouTube. Если не работает — вернитесь:

   ```bash
   sudo zapret-ctl profile use current
   ```

## Как удалить?

```bash
sudo ./uninstall.sh
```

Или вручную:

```bash
sudo systemctl disable --now zapret
sudo /opt/zapret/uninstall_easy.sh 2>/dev/null || true
sudo rm -rf /opt/zapret
sudo rm -f /usr/lib/systemd/system/zapret.service
sudo rm -f /usr/local/bin/zapret-ctl
sudo rm -rf /usr/local/lib/zapret-youtube
sudo systemctl daemon-reload
```

Записи `0.0.0.0 …googlevideo.com` uninstall не возвращает — именно они ломали видео. DNS-настройки тоже не трогает.

## Где логи?

```bash
zapret-ctl logs -n 100
zapret-ctl logs -f
```

Или:

```bash
journalctl -u zapret -n 100 --no-pager
```
