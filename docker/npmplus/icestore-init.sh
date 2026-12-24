#!/bin/sh
# IceStore start script for NPMplus.
#
#   - COOKIE_SECRET set in the app settings: used as it is.
#   - Otherwise /data/.icestore-cookie-secret, made on the first start
#     (64 hex characters, as upstream suggests), is passed with
#     COOKIE_SECRET_FILE, so admin sign-ins and API tokens survive restarts.
# Then upstream's entrypoint.
set -eu

DATA=${NPMPLUS_DATA:-/data}
FILE=$DATA/.icestore-cookie-secret
log() { echo "[icestore] $*"; }

if [ -n "${COOKIE_SECRET:-}" ]; then
  unset COOKIE_SECRET_FILE
else
  unset COOKIE_SECRET
  if [ ! -s "$FILE" ]; then
    mkdir -p "$DATA"
    old=$(umask); umask 077
    tr -dc 'a-f0-9' < /dev/urandom | head -c 64 > "$FILE.tmp"
    mv "$FILE.tmp" "$FILE"
    umask "$old"
    log "first start: made the cookie secret in $FILE"
  fi
  COOKIE_SECRET_FILE=$FILE
  export COOKIE_SECRET_FILE
fi

log "NPMplus admin page: https://<your ZimaOS IP>:7659 (accept the self-signed certificate; the setup wizard makes the first admin)."
exec "$@"
