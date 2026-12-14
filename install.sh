#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/files/zapret"
UNIT_FILE="$SCRIPT_DIR/files/zapret.service"
INSTALL_DIR="/opt/zapret"
UNIT_TARGET="/usr/lib/systemd/system/zapret.service"
SERVICE_NAME="zapret.service"

info() { printf '[zapret] %s\n' "$*"; }
fail() { printf '[zapret] ОШИБКА: %s\n' "$*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || fail "Запустите через sudo: sudo ./install.sh"
command -v systemctl >/dev/null 2>&1 || fail "systemd не найден. Пакет рассчитан на Linux с systemd."
[[ -d "$SRC_DIR" ]] || fail "Не найдена папка files/zapret."
[[ -f "$UNIT_FILE" ]] || fail "Не найден files/zapret.service."
[[ -f "$SCRIPT_DIR/zapret-ctl" ]] || fail "Не найден zapret-ctl."
[[ -f "$SCRIPT_DIR/VERSION.txt" ]] || fail "Не найден VERSION.txt."
[[ -f "$SCRIPT_DIR/setup-dns.sh" ]] || fail "Не найден setup-dns.sh."

install_deps() {
	if command -v dnf >/dev/null 2>&1; then
		info "Устанавливаю зависимости через dnf..."
		dnf install -y nftables libnetfilter_queue libnfnetlink libmnl curl >/dev/null || fail "Не удалось установить зависимости через dnf."
	elif command -v apt-get >/dev/null 2>&1; then
		info "Устанавливаю зависимости через apt..."
		apt-get update -qq || fail "Не удалось выполнить apt-get update."
		DEBIAN_FRONTEND=noninteractive apt-get install -y nftables libnetfilter-queue1 libnfnetlink0 libmnl0 curl >/dev/null || fail "Не удалось установить зависимости через apt."
	elif command -v pacman >/dev/null 2>&1; then
		info "Устанавливаю зависимости через pacman..."
		pacman -S --needed --noconfirm nftables libnetfilter_queue libnfnetlink libmnl curl >/dev/null || fail "Не удалось установить зависимости через pacman. Выполните sudo pacman -Syu и повторите установку."
	else
		fail "Не найден dnf/apt/pacman. Установите вручную: nftables, libnetfilter_queue, libnfnetlink, libmnl, curl."
	fi
}

need_deps=0
command -v nft >/dev/null 2>&1 || need_deps=1
if command -v ldd >/dev/null 2>&1; then
	if ldd "$SRC_DIR/binaries/my/nfqws" 2>/dev/null | grep -q 'not found'; then
		need_deps=1
	fi
fi
if [[ $need_deps -eq 1 ]]; then
	install_deps
fi

# Stop an old service before replacing /opt/zapret and the unit file.
systemctl stop "$SERVICE_NAME" >/dev/null 2>&1 || true

previous_profile=""
if [[ -L "$INSTALL_DIR/strategy.conf" ]]; then
	previous_profile="$(basename "$(readlink "$INSTALL_DIR/strategy.conf")")"
	previous_profile="${previous_profile%.conf}"
fi

if [[ -e "$INSTALL_DIR" ]]; then
	backup="${INSTALL_DIR}.bak-$(date +%Y%m%d-%H%M%S)"
	info "Сохраняю существующий $INSTALL_DIR в $backup"
	mv "$INSTALL_DIR" "$backup"
fi

info "Копирую zapret в $INSTALL_DIR..."
install -d -m 0755 /opt
cp -a "$SRC_DIR" "$INSTALL_DIR"
chown -R root:root "$INSTALL_DIR"
chmod +x "$INSTALL_DIR/init.d/sysv/zapret" 2>/dev/null || true
chmod +x "$INSTALL_DIR"/binaries/my/* 2>/dev/null || true

if [[ -n "$previous_profile" && -f "$INSTALL_DIR/profiles/${previous_profile}.conf" ]]; then
	ln -sfn "profiles/${previous_profile}.conf" "$INSTALL_DIR/strategy.conf"
	info "Активный профиль стратегии сохранён: $previous_profile"
elif [[ ! -e "$INSTALL_DIR/strategy.conf" ]]; then
	ln -sfn profiles/current.conf "$INSTALL_DIR/strategy.conf"
fi

if ! "$INSTALL_DIR/binaries/my/nfqws" --version >/dev/null 2>&1; then
	fail "Бинарник nfqws не запускается на этой системе. Пакет собран для Linux x86_64 (проверен на Fedora 45). Попробуйте пересобрать: sudo $INSTALL_DIR/install_bin.sh, затем заново запустите install.sh."
fi

if [[ -e /etc/systemd/system/zapret.service ]]; then
	info "Найден /etc/systemd/system/zapret.service — сохраняю его в резервную копию."
	mv /etc/systemd/system/zapret.service "/etc/systemd/system/zapret.service.bak-$(date +%Y%m%d-%H%M%S)"
fi

info "Устанавливаю systemd-службу..."
install -d -m 0755 /usr/lib/systemd/system
install -m 0644 "$UNIT_FILE" "$UNIT_TARGET"

info "Устанавливаю zapret-ctl..."
install -d -m 0755 /usr/local/bin /usr/local/lib/zapret-youtube
install -m 0755 "$SCRIPT_DIR/zapret-ctl" /usr/local/bin/zapret-ctl
install -m 0755 "$SCRIPT_DIR/setup-dns.sh" /usr/local/lib/zapret-youtube/setup-dns.sh
install -m 0644 "$SCRIPT_DIR/VERSION.txt" /usr/local/lib/zapret-youtube/VERSION

HOSTS=/etc/hosts
if grep -qE '^[[:space:]]*0\.0\.0\.0[[:space:]]+[^#]*(googlevideo\.com|youtube\.com|youtu\.be|ytimg\.com)' "$HOSTS"; then
	cp -a "$HOSTS" "/etc/hosts.bak-zapret-$(date +%Y%m%d-%H%M%S)"
	sed -i -E '/^[[:space:]]*0\.0\.0\.0[[:space:]]+[^#]*(googlevideo\.com|youtube\.com|youtu\.be|ytimg\.com)/d' "$HOSTS"
	info "Удалены блокирующие записи YouTube из /etc/hosts (резервная копия сохранена)."
	if systemctl is-active --quiet systemd-resolved 2>/dev/null; then
		systemctl restart systemd-resolved >/dev/null 2>&1 || true
	fi
fi

systemctl daemon-reload
systemctl enable "$SERVICE_NAME" >/dev/null
if ! systemctl start "$SERVICE_NAME"; then
	fail "Служба zapret не запустилась. Смотрите: journalctl -u zapret -n 50"
fi
sleep 1
systemctl is-active --quiet "$SERVICE_NAME" || fail "Служба zapret не активна. Смотрите: journalctl -u zapret -n 50"

info "zapret запущен и добавлен в автозапуск."
if command -v curl >/dev/null 2>&1; then
	code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 12 https://www.youtube.com/ || true)"
	info "Проверка https://www.youtube.com/: HTTP ${code:-000}"
fi

cat <<'EOF'

Готово.
  Статус:      zapret-ctl status
  Диагностика: sudo zapret-ctl doctor
  Остановить:  sudo zapret-ctl stop
  Запустить:   sudo zapret-ctl start
  Удалить:     sudo ./uninstall.sh

Также работают обычные команды systemctl.
VPN должен быть выключен. После установки перезапустите браузер.
EOF
