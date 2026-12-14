#!/usr/bin/env bash
set -u

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo ./diagnose.sh" >&2; exit 1; }

echo "== Служба zapret =="
systemctl status zapret.service --no-pager -l 2>&1 | head -25

echo
echo "== Процесс nfqws =="
ps -eo pid,cmd | grep -E 'nfqws' | grep -v grep || echo "процесс не найден"

echo
echo "== Таблицы nftables =="
nft list tables 2>/dev/null || true

echo
echo "== Блокирующие записи в /etc/hosts =="
grep -nEi '^[[:space:]]*0\.0\.0\.0.*(googlevideo|youtube|ytimg|youtu\.be)' /etc/hosts || echo "не найдены"

echo
echo "== DNS =="
if command -v resolvectl >/dev/null 2>&1; then
	resolvectl status 2>/dev/null | sed -n '1,22p'
else
	cat /etc/resolv.conf
fi

echo
echo "== Проверка YouTube =="
if command -v curl >/dev/null 2>&1; then
	curl -4 -sI --max-time 12 https://www.youtube.com/ -o /dev/null -w 'HTTP %{http_code}, время %{time_total} с\n' || true
	resolvectl query googlevideo.com 2>&1 | head -6 || true
else
	echo "curl не установлен"
fi
