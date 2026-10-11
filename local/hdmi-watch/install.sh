#!/usr/bin/env bash
# Install/remove the hdmi-watch logger. Run with sudo.
# Usage: sudo local/hdmi-watch/install.sh [install|uninstall]
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
((EUID == 0)) || exec sudo "$0" "$@"

case "${1:-install}" in
install)
	install -Dm755 "$here/hdmi-watch" /usr/local/bin/hdmi-watch
	install -Dm755 "$here/system-sleep-hook" /usr/lib/systemd/system-sleep/hdmi-watch
	install -Dm644 "$here/hdmi-watch.service" /etc/systemd/system/hdmi-watch.service
	systemctl daemon-reload
	systemctl enable --now hdmi-watch.service
	systemctl restart hdmi-watch.service
	echo "logging to /var/log/hdmi-watch/"
	;;
uninstall)
	systemctl disable --now hdmi-watch.service || true
	rm -f /usr/local/bin/hdmi-watch /usr/lib/systemd/system-sleep/hdmi-watch \
		/etc/systemd/system/hdmi-watch.service
	systemctl daemon-reload
	echo 0 >/sys/module/drm/parameters/debug
	echo "removed (logs kept in /var/log/hdmi-watch/)"
	;;
*) echo "usage: $0 install|uninstall" >&2; exit 1 ;;
esac
