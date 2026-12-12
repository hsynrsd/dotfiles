#!/usr/bin/env bash
# Steel Quickshell HUD: install Quickshell, enable the user service, bind the toggle.
# The QML/scripts/service/desktop files are the `quickshell` stow package (run install.sh first).
# Run with: sudo bash 10-quickshell.sh
set -eu
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
U=${SUDO_USER:?run via sudo from your user}
uid=$(id -u "$U")
runu() { runuser -u "$U" -- env XDG_RUNTIME_DIR=/run/user/"$uid" \
  DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/"$uid"/bus "$@"; }

echo "── Quickshell ───────────────────────"
dnf -y copr enable errornointernet/quickshell
dnf -y install quickshell jq        # jq used by the stats collector

echo "── enable the HUD user service ──────"
runu systemctl --user daemon-reload
runu systemctl --user enable --now steel-hud.service || true

echo "── bind toggle: Meta+Shift+H ────────"
runu kwriteconfig6 --file kglobalshortcutsrc \
  --group services --group steel-hud-toggle.desktop --key _launch "Meta+Shift+H"
runu kbuildsycoca6 >/dev/null 2>&1 || true

echo "✓ Steel HUD installed."
echo "  Toggle now:   quickshell ipc call hud toggle"
echo "  Meta+Shift+H: works after the next logout/login (kglobalaccel lives in"
echo "                kwin_wayland and only loads file-written shortcuts at login)."
echo "  logs: journalctl --user -u steel-hud -f"
