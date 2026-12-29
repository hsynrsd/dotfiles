#!/usr/bin/env bash
# Frees space on the Fedora drive.
# - Container storage lives on /mnt/innovation/Containers and is bind-mounted back to
#   ~/.local/share/containers, so podman sees the same path as before.
# - Downloads and Bottles were moved to /mnt/innovation as your user and replaced with symlinks (no root needed).
# - Clears the PackageKit/dnf caches, trims the journal, and drops old home snapshots, which still
#   hold the moved data until they are deleted.
# Run with: sudo bash 09-offload-innovation.sh
set -eu
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
U=${SUDO_USER:?run via sudo from your user}
H=$(getent passwd "$U" | cut -d: -f6)
SRC=/mnt/innovation/Containers
DST=$H/.local/share/containers

echo "── containers: bind mount ───────────"
mountpoint -q /mnt/innovation || { echo "/mnt/innovation is not mounted"; exit 1; }
[ -d "$SRC/storage" ] || { echo "$SRC/storage missing"; exit 1; }
semanage fcontext -a -e "$DST" "$SRC" 2>/dev/null || semanage fcontext -m -e "$DST" "$SRC"
restorecon -R "$SRC"
if ! grep -q " $DST " /etc/fstab; then
  cp /etc/fstab /etc/fstab.bak-offload
  echo "$SRC  $DST  none  bind,nofail,x-systemd.requires-mounts-for=/mnt/innovation  0 0" >> /etc/fstab
fi
systemctl daemon-reload
# stop the user's podman pause process so the old (empty) dir isn't held open
pkill -u "$U" -x catatonit 2>/dev/null || true
mountpoint -q "$DST" || mount "$DST"
sudo -u "$U" XDG_RUNTIME_DIR=/run/user/$(id -u "$U") podman ps -a --format '{{.Names}}' | tr '\n' ' '; echo

echo "── caches & logs ────────────────────"
rm -rf /var/cache/PackageKit/*
dnf -y clean all >/dev/null
journalctl --vacuum-size=200M

echo "── snapshots ────────────────────────"
# every existing home snapshot still contains the moved files; drop them and start fresh
nums=$(snapper -c home --csvout list --columns number | tail -n +2 | grep -vx 0 | tr '\n' ' ')
[ -n "$nums" ] && snapper -c home delete $nums
snapper -c home create -d "after offload to innovation"
snapper -c root cleanup number
snapper -c root cleanup timeline

echo "── done ─────────────────────────────"
btrfs filesystem sync /
df -h /
