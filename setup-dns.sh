#!/usr/bin/env bash
set -Eeuo pipefail

MODE="enable"
if [[ ${1:-} == "--revert" ]]; then
	MODE="revert"
elif [[ -n ${1:-} ]]; then
	echo "Использование: sudo ./setup-dns.sh [--revert]" >&2
	exit 1
fi

[[ $EUID -eq 0 ]] || { echo "Запустите через sudo: sudo ./setup-dns.sh" >&2; exit 1; }
command -v systemctl >/dev/null 2>&1 || { echo "systemd не найден" >&2; exit 1; }
systemctl is-active --quiet systemd-resolved || { echo "systemd-resolved не активен — включите его или настройте DNS вручную." >&2; exit 1; }

DROPIN_DIR="/etc/systemd/resolved.conf.d"
DROPIN="$DROPIN_DIR/99-zapret-dot.conf"

configure_nm() {
	local value="$1"
	command -v nmcli >/dev/null 2>&1 || return 0
	while IFS= read -r conn; do
		[[ -n "$conn" && "$conn" != "lo" ]] || continue
		nmcli connection modify "$conn" ipv4.ignore-auto-dns "$value" ipv6.ignore-auto-dns "$value" >/dev/null 2>&1 || true
	done < <(nmcli -g NAME connection show 2>/dev/null || true)

	while IFS= read -r conn; do
		[[ -n "$conn" && "$conn" != "lo" ]] || continue
		nmcli connection up "$conn" >/dev/null 2>&1 || true
	done < <(nmcli -g NAME connection show --active 2>/dev/null || true)
}

if [[ $MODE == "enable" ]]; then
	install -d -m 0755 "$DROPIN_DIR"
	cat >"$DROPIN" <<'EOF'
[Resolve]
DNS=1.1.1.1#cloudflare-dns.com 9.9.9.9#dns.quad9.net
DNSOverTLS=yes
EOF
	systemctl restart systemd-resolved
	configure_nm yes
	command -v resolvectl >/dev/null 2>&1 && resolvectl flush-caches >/dev/null 2>&1 || true
	echo "[zapret] DNS-over-TLS включён (1.1.1.1 / 9.9.9.9)."
	if command -v resolvectl >/dev/null 2>&1; then
		resolvectl status | sed -n '1,12p'
	fi
else
	rm -f "$DROPIN"
	systemctl restart systemd-resolved
	configure_nm no
	command -v resolvectl >/dev/null 2>&1 && resolvectl flush-caches >/dev/null 2>&1 || true
	echo "[zapret] DNS-over-TLS отключён, DNS снова берётся из настроек сети/DHCP."
fi
