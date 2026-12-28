#!/bin/sh
# IceStore start script for the Spacedrive server. Runs as root, once per start:
#   - SD_AUTH set in the app settings wins (user:password pairs, or disabled).
#   - Blank: admin with a random password made on the first start and kept in
#     /data/.icestore-auth, so it stays the same after updates.
# Then upstream's entrypoint (users, time zone, folder owner, sd-server).
set -eu

DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
AUTH_FILE=$DATA/.icestore-auth
if [ -z "${SD_AUTH:-}" ]; then
  if [ ! -s "$AUTH_FILE" ]; then
    umask 077
    printf 'admin:%s' "$(head -c 18 /dev/urandom | od -An -tx1 | tr -d ' \n')" > "$AUTH_FILE.tmp"
    mv "$AUTH_FILE.tmp" "$AUTH_FILE"
    umask 022
    log "first start: made a sign-in password (kept in the data folder)"
  fi
  SD_AUTH=$(cat "$AUTH_FILE")
fi
export SD_AUTH

cred_reset
cred_add URL "http://<your ZimaOS IP>:8435"
case $SD_AUTH in
  disabled) cred_note "Sign-in is off (SD_AUTH=disabled)." ;;
  *)
    cred_add USER "${SD_AUTH%%:*}"
    first=${SD_AUTH%%,*}
    cred_add PASSWORD "${first#*:}"
    ;;
esac
CRED_DELAY=15 /usr/local/lib/icestore/credentials.sh &

exec /usr/bin/entrypoint.sh "$@"
