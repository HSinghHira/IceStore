#!/bin/sh
# IceStore start script for Open Notebook. Upstream needs a long random
# OPEN_NOTEBOOK_ENCRYPTION_KEY (it encrypts the AI provider keys saved in the
# database) and leaves sign-in off unless OPEN_NOTEBOOK_PASSWORD is set. This
# script gives each install its own of both, kept in /app/data/.icestore/:
#
#   - Variable set in the app settings: that value is used and saved.
#   - Blank or missing: the saved value, or a new random one on first start.
#   - OPEN_NOTEBOOK_PASSWORD=off: sign-in stays off (upstream's default).
#
# Then it hands over to upstream's entrypoint and supervisord.
set -eu

DIR=/app/data/.icestore
KEY_FILE=$DIR/encryption_key
PASS_FILE=$DIR/password
log() { echo "[icestore] $*"; }

mkdir -p "$DIR" /mydata
umask 077

# keep NAME FILE: use $NAME when set (and save it), else the file, else make one.
keep() {
  eval "val=\${$1:-}"
  if [ -n "$val" ]; then
    if [ -s "$2" ] && [ "$(cat "$2")" != "$val" ]; then
      cp "$2" "$2.previous"
      log "$1 differs from the saved one; using $1 (old value kept in $(basename "$2").previous)."
    fi
    printf '%s' "$val" > "$2.tmp"
    mv "$2.tmp" "$2"
  elif [ ! -s "$2" ]; then
    head -c "$3" /dev/urandom | od -An -tx1 | tr -d ' \n' > "$2.tmp"
    mv "$2.tmp" "$2"
    log "first start: made $1 ($(basename "$2") in the data folder). Back it up with the rest of the folder."
  fi
  export "$1=$(cat "$2")"
}

keep OPEN_NOTEBOOK_ENCRYPTION_KEY "$KEY_FILE" 32

PASSWORD_OFF=0
if [ "${OPEN_NOTEBOOK_PASSWORD:-}" = off ]; then
  PASSWORD_OFF=1
  unset OPEN_NOTEBOOK_PASSWORD
  log "OPEN_NOTEBOOK_PASSWORD=off: sign-in is off, anyone who can reach the page can use it."
else
  keep OPEN_NOTEBOOK_PASSWORD "$PASS_FILE" 12
fi
umask 022

# CREDENTIALS banner (docker/_common).
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7280"
if [ "$PASSWORD_OFF" = 1 ]; then
  cred_note "Sign-in is off (OPEN_NOTEBOOK_PASSWORD=off)."
else
  cred_add PASSWORD "$OPEN_NOTEBOOK_PASSWORD"
  cred_note "Also saved in /DATA/AppData/open-notebook/data/.icestore/password. Scripts send it as Authorization: Bearer <password>."
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8502/" &

exec /app/scripts/docker-entrypoint.sh "$@"
