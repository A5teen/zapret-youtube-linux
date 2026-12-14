#!/usr/bin/env bash
set -Eeuo pipefail

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo ./uninstall.sh" >&2; exit 1; }

echo "[zapret] Останавливаю и отключаю службу..."
systemctl stop zapret.service >/dev/null 2>&1 || true
systemctl disable zapret.service >/dev/null 2>&1 || true
systemctl stop zapret-list-update.timer >/dev/null 2>&1 || true
systemctl disable zapret-list-update.timer >/dev/null 2>&1 || true

# Let upstream clean cron/iptables/nftables entries if they are present.
if [[ -x /opt/zapret/uninstall_easy.sh ]]; then
	/opt/zapret/uninstall_easy.sh >/dev/null 2>&1 || true
fi

echo "[zapret] Удаляю службы и файлы..."
rm -f /etc/systemd/system/zapret.service
rm -f /usr/lib/systemd/system/zapret.service
rm -f /usr/lib/systemd/system/zapret-list-update.service
rm -f /usr/lib/systemd/system/zapret-list-update.timer
rm -f /etc/systemd/system/multi-user.target.wants/zapret.service
rm -f /etc/systemd/system/timers.target.wants/zapret-list-update.timer
find /etc/systemd/system -maxdepth 2 -type l \
	\( -name 'zapret.service' -o -name 'zapret-list-update.timer' \) \
	-delete 2>/dev/null || true

systemctl daemon-reload
nft delete table inet zapret >/dev/null 2>&1 || true

rm -rf /opt/zapret
rm -f /usr/local/bin/zapret-ctl
rm -rf /usr/local/lib/zapret-youtube

echo
echo "zapret удалён."
echo "Резервные копии /etc/hosts (если создавались) остались в /etc/hosts.bak-zapret-*"
echo "Старые версии /opt/zapret (если были) остались в /opt/zapret.bak-*"
echo "Если вы включали DNS-over-TLS через setup-dns.sh, отключите его:"
echo "  sudo ./setup-dns.sh --revert"
