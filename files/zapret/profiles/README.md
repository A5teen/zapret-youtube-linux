# Профили стратегий

Каждый `*.conf` содержит только переменную `NFQWS_OPT`. Активный профиль — symlink
`/opt/zapret/strategy.conf`. Переключение:

```bash
sudo zapret-ctl profile use current
```

или через меню: `sudo zapret-ctl config` → `Стратегия`.

## Профили

- `current` — текущая рабочая стратегия для YouTube/googlevideo. Отдельное правило для `googlevideo.com`.
- `upstream` — стратегия по умолчанию из upstream zapret.
- `fake-ttl3` — альтернатива с `fake`, TTL=3 и рандомизированным fake TLS. Найдена через blockcheck; может работать на другом DPI.

## Добавить свой профиль

Создайте `/opt/zapret/profiles/my.conf` с содержимым вида:

```sh
NFQWS_OPT="
--filter-tcp=80 --dpi-desync=fake,multisplit --dpi-desync-split-pos=method+2 --dpi-desync-fooling=md5sig <HOSTLIST> --new
--filter-tcp=443 --dpi-desync=fake,multidisorder --dpi-desync-split-pos=1,midsld --dpi-desync-fooling=badseq,md5sig <HOSTLIST> --new
--filter-udp=443 --dpi-desync=fake --dpi-desync-repeats=6 <HOSTLIST_NOAUTO>
"
```

Затем:

```bash
sudo zapret-ctl profile use my
```

После смены профиля служба перезапускается. Проверьте доступ к YouTube через `zapret-ctl status` и `zapret-ctl test`.

Профиль может использовать только `NFQWS_OPT`; остальные настройки
(`MODE_FILTER`, `DISABLE_IPV6`, списки доменов и т.д.) остаются в `/opt/zapret/config`.
