#!/bin/sh
# IceStore start script for Shifter. Runs once per start:
#
#   - SECRET_KEY: set in the app settings wins; blank means the one in
#     /home/app/web/db/.icestore-secret-key, made on first start.
#   - DATABASE: blank means sqlite (in /home/app/web/db).
#   - Blank variables are dropped, so the app uses its defaults
#     (ZimaOS passes settings left empty as empty strings).
#
# Then upstream's entrypoint runs, unchanged. It stops at once when
# SHIFTER_URL is not set.
set -eu

KEY_FILE=/home/app/web/db/.icestore-secret-key
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /home/app/web/db /home/app/web/media

umask 077
if [ ! -s "$KEY_FILE" ]; then
  head -c 48 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$KEY_FILE.tmp"
  mv "$KEY_FILE.tmp" "$KEY_FILE"
  log "first start: made the secret key in $KEY_FILE."
fi
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(cat "$KEY_FILE")
[ -n "${DATABASE:-}" ] || DATABASE=sqlite
export SECRET_KEY DATABASE

if [ -z "${SHIFTER_URL:-}" ]; then
  log "SHIFTER_URL is not set. Set it in the app settings to the address you open Shifter at, like http://192.168.1.10:7590."
fi

exec "$@"
