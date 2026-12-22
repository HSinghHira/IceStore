#!/bin/sh
# Headstarr start script for IceStore. Runs as root, makes the folders
# Headstarr writes to, gives them to PUID:PGID (the ZimaOS user, so
# Jellyfin and the file manager can use them) and starts icestore-start.mjs
# as that user. icestore-start.mjs writes headstarr.config.json from the
# app settings and then starts Headstarr itself.
set -eu

PUID="${PUID:-1000}"
PGID="${PGID:-1000}"
case "$PUID" in ''|*[!0-9]*) PUID=1000 ;; esac
case "$PGID" in ''|*[!0-9]*) PGID=1000 ;; esac

CONFIG_DIR=$(dirname "${HEADSTARR_CONFIG:-/config/headstarr.config.json}")
PLACEHOLDER_DIR="${PLACEHOLDER_DIR:-/DATA/Media/Headstarr}"

mkdir -p "$CONFIG_DIR" "$PLACEHOLDER_DIR"
chown "$PUID:$PGID" "$CONFIG_DIR" "$PLACEHOLDER_DIR"
chown -R "$PUID:$PGID" "$CONFIG_DIR"

# Docker hands stdout/stderr to root; let the app user write to them too.
chown "$PUID:$PGID" "/proc/$$/fd/1" "/proc/$$/fd/2" || true

echo "[icestore] starting Headstarr as $PUID:$PGID"
exec setpriv --reuid="$PUID" --regid="$PGID" --clear-groups "$@"
