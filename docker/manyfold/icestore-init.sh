#!/bin/sh
# IceStore start script for Manyfold solo (runs as root, then s6 /init):
#   - SECRET_KEY_BASE: one set in the app settings wins; otherwise the one in
#     /config/.icestore-secret-key-base, made on the first start. Changing it
#     signs everybody out.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
#   - PUID/PGID default to 1000 when blank (upstream has no default).
set -eu

KEY_FILE=/config/.icestore-secret-key-base
mkdir -p /config

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

if [ -z "${SECRET_KEY_BASE:-}" ]; then
  if [ ! -s "$KEY_FILE" ]; then
    (umask 077; head -c 64 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$KEY_FILE.tmp")
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    echo "[icestore] first start: made SECRET_KEY_BASE in /config/.icestore-secret-key-base"
  fi
  SECRET_KEY_BASE=$(cat "$KEY_FILE")
fi
[ -n "$SECRET_KEY_BASE" ] || { echo "[icestore] could not make SECRET_KEY_BASE"; exit 1; }
export SECRET_KEY_BASE

# Upstream's s6 scripts run "chown $PUID:$PGID" with no fallback, so a blank
# or missing PUID/PGID gives "chown: unknown group" and files owned by root.
export PUID=${PUID:-1000} PGID=${PGID:-1000}

exec /init "$@"
