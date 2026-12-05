#!/bin/bash
# IceStore start script for Gameyfin (runs as root, then upstream's
# entrypoint drops to the gameyfin user):
#   - APP_KEY: one set in the app settings wins; otherwise the one in
#     /opt/gameyfin/.icestore-app-key, made on the first start. Never change
#     it afterwards: saved settings are encrypted with it.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -euo pipefail

KEY_FILE=/opt/gameyfin/.icestore-app-key
mkdir -p /opt/gameyfin

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

if [ -z "${APP_KEY:-}" ]; then
  if [ ! -s "$KEY_FILE" ]; then
    (umask 077; openssl rand -base64 32 | tr -d '\n' > "$KEY_FILE.tmp")
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    echo "[icestore] first start: made APP_KEY in /opt/gameyfin/.icestore-app-key (back it up with your data)"
  fi
  APP_KEY=$(cat "$KEY_FILE")
fi
[ -n "$APP_KEY" ] || { echo "[icestore] could not make APP_KEY"; exit 1; }
export APP_KEY

exec /entrypoint.sh "$@"
