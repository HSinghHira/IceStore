#!/bin/sh
# IceStore start script for Slink (runs as root, then upstream's entrypoint):
#
#   - ADMIN_PASSWORD: one set in the app settings wins; otherwise the one in
#     /app/var/data/keys/icestore-admin-password, made on the first start.
#     Upstream creates the admin (ADMIN_EMAIL) only when it does not exist.
#   - ORIGIN: blanked when it is upstream's http://localhost:3000, blank, or
#     still the [ZIMAOS-IP-ADDRESS] placeholder, so the app follows the
#     browser's address. A real address (https://img.example.com) is kept.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -eu

KEYS=/app/var/data/keys
PW_FILE=$KEYS/icestore-admin-password
mkdir -p "$KEYS"

case "${ORIGIN:-}" in
  ''|http://localhost:3000|*'[ZIMAOS-IP-ADDRESS]'*) ORIGIN= ;;
esac

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

# The API reads %env(ORIGIN)% and fails to boot when it is missing, so it is
# kept as an empty string: the web server (server.js, adapter-node) treats ""
# as unset and follows the browser's address. PHP's date.timezone is ${TZ},
# so a blank TZ becomes UTC.
export ORIGIN="${ORIGIN:-}"
export TZ="${TZ:-UTC}"

ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
if [ -z "${ADMIN_PASSWORD:-}" ]; then
  if [ ! -s "$PW_FILE" ]; then
    (umask 077; head -c 18 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-20 > "$PW_FILE.tmp")
    mv "$PW_FILE.tmp" "$PW_FILE"
    echo "[icestore] first start: made the admin password in $PW_FILE"
  fi
  ADMIN_PASSWORD=$(cat "$PW_FILE")
fi
[ -n "$ADMIN_PASSWORD" ] || { echo "[icestore] could not make the admin password"; exit 1; }
export ADMIN_EMAIL ADMIN_PASSWORD

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "${ORIGIN:-http://<your ZimaOS IP>:7124}"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the first password. If you changed it in Slink, use yours."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

exec /usr/local/bin/entrypoint "$@"
