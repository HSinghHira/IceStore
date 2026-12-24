#!/bin/sh
# IceStore start script for Cronmaster. Runs as root, once per start:
#
#   - AUTH_PASSWORD set in the app settings: used, as upstream would.
#   - AUTH_PASSWORD blank or missing: the password in
#     /app/data/.icestore-password is used, made on the first start.
#   - variables left blank in the app settings are dropped, so upstream's
#     defaults apply instead of empty values.
# Then a CREDENTIALS box is printed and upstream's entrypoint runs.
set -eu

PW_FILE=/app/data/.icestore-password
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p /app/data /app/scripts /app/snippets
if [ -z "${AUTH_PASSWORD:-}" ]; then
  if [ ! -s "$PW_FILE" ]; then
    umask 077
    head -c 18 /dev/urandom | base64 | tr -d '\n/+=' > "$PW_FILE.tmp"
    mv "$PW_FILE.tmp" "$PW_FILE"
    umask 022
    log "first start: made this install's sign-in password (/app/data/.icestore-password)"
  fi
  AUTH_PASSWORD=$(cat "$PW_FILE")
fi
export AUTH_PASSWORD

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7604"
cred_add PASSWORD "$AUTH_PASSWORD"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/api/health &

exec docker-entrypoint.sh "$@"
