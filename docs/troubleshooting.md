# Диагностика

Начните с:

```bash
zapret-ctl doctor
zapret-ctl status
```

`doctor` проверяет службу, `nfqws`, nftables, `/etc/hosts`, DNS, домены, профиль стратегии, VPN, конфликтующие процессы и доступ к YouTube.

`doctor --fix` (под root) удаляет блокирующие записи из `/etc/hosts`, включает автозапуск, перезапускает `systemd-resolved` и службу. Остальное не меняет.

## Симптом → что делать

### Сайт YouTube открывается, картинки есть, видео нет

1. Проверьте `/etc/hosts`:

   ```bash
   grep -Ei 'googlevideo|youtube|ytimg' /etc/hosts
   ```

   Строк `0.0.0.0` быть не должно.

2. Примените исправление:

   ```bash
   sudo zapret-ctl doctor --fix
   ```

3. Проверьте, какой профиль активен:

   ```bash
   zapret-ctl profile current
   sudo zapret-ctl profile use current
   ```

4. Проверьте доступ:

   ```bash
   zapret-ctl test
   ```

### Служба не активна

```bash
systemctl status zapret
zapret-ctl logs -n 100
```

Частые причины: нет `nftables`/библиотек, несовместимый бинарник, ошибка в профиле. Попробуйте вернуться на профиль `current`.

### YouTube не грузится, хотя всё выглядит рабочим

- Убедитесь, что VPN выключен. Если он активен, проверка YouTube идёт через VPN.
- Проверьте `zapret-ctl status` — там будет строка `VPN: обнаружен: ...`.
- Попробуйте другой профиль:

  ```bash
  sudo zapret-ctl profile use upstream
  zapret-ctl test
  ```

- Если не помогло — запустите `sudo zapret-ctl tune`: он остановит службу, прогонит blockcheck в quick-режиме и предложит сохранить рабочую стратегию как профиль. Quick может занять десятки минут; `--full` — полный перебор. Ctrl-C останавливает скан с разбором найденного.

### DNS не резолвит/подменяется

```bash
resolvectl status
resolvectl query www.youtube.com
```

Если `systemd-resolved` активен, можно включить DNS-over-TLS:

```bash
sudo zapret-ctl config
# → 3) DNS-over-TLS
```

или:

```bash
sudo /usr/local/lib/zapret-youtube/setup-dns.sh
```

Если `systemd-resolved` не используется, этот шаг не подойдёт — настройте DNS вручную.

### После установки не работает интернет

Проверьте, что служба не сломала DNS/правила:

```bash
sudo zapret-ctl stop
```

Если интернет вернулся — проблема в zapret/профиле. Запустите:

```bash
zapret-ctl doctor
zapret-ctl logs -n 100
```

## Логи

```bash
zapret-ctl logs -n 100
zapret-ctl logs -f
journalctl -u zapret -n 100 --no-pager
```

## Сброс к рабочему состоянию

```bash
sudo zapret-ctl profile use current
sudo zapret-ctl doctor --fix
zapret-ctl status
```

## Удаление

```bash
sudo ./uninstall.sh
```

или:

```bash
sudo systemctl disable --now zapret
sudo /opt/zapret/uninstall_easy.sh 2>/dev/null || true
sudo rm -rf /opt/zapret
sudo rm -f /usr/lib/systemd/system/zapret.service
sudo rm -f /usr/local/bin/zapret-ctl
sudo rm -rf /usr/local/lib/zapret-youtube
sudo systemctl daemon-reload
```

## Отчёт для issue

Приложите:

- дистрибутив и версию ядра;
- провайдера/регион (если не секрет);
- вывод `zapret-ctl doctor`;
- вывод `zapret-ctl profile current`;
- `zapret-ctl logs -n 100`;
- что уже пробовали.

Не прикладывайте пароли, токены и приватные ключи.
