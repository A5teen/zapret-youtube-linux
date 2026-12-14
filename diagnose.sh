#!/usr/bin/env bash
if command -v zapret-ctl >/dev/null 2>&1; then
	exec zapret-ctl doctor "$@"
fi

echo "zapret-ctl не установлен. Установите пакет: sudo ./install.sh" >&2
exit 1
