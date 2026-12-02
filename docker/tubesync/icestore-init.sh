#!/bin/bash
# IceStore start script for TubeSync. Runs as root, then hands over to s6:
#
#   - DJANGO_SECRET_KEY: one set in the app settings wins; otherwise the one in
#     /config/.secret_key, made on first start.
#   - Every other blank variable is dropped, so TubeSync uses its default.
set -euo pipefail

KEY_FILE=/config/.secret_key
mkdir -p /config

if [ -z "${DJANGO_SECRET_KEY:-}" ]; then
  if [ ! -s "$KEY_FILE" ]; then
    (umask 077; python3 -c 'import secrets; print(secrets.token_urlsafe(48))' > "$KEY_FILE.tmp")
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    echo "[icestore] first start: made DJANGO_SECRET_KEY in /config/.secret_key"
  fi
  DJANGO_SECRET_KEY=$(cat "$KEY_FILE")
fi
[ -n "$DJANGO_SECRET_KEY" ] || { echo "[icestore] could not make DJANGO_SECRET_KEY"; exit 1; }
export DJANGO_SECRET_KEY

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# s6-overlay keeps the environment of /init for every service.
exec /init "$@"
