#!/bin/sh
# IceStore start script for Dragonfly. Runs once per start:
#
#   - DFLY_requirepass: set in the app settings wins; blank means the one in
#     /data/.icestore-password, made on first start.
#   - Blank variables are dropped, so the app uses its defaults
#     (ZimaOS passes settings left empty as empty strings).
#
# Then upstream's command runs, unchanged.
set -eu

PASS_FILE=/data/.icestore-password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /data

umask 077
if [ -n "${DFLY_requirepass:-}" ]; then
  :
elif [ -s "$PASS_FILE" ]; then
  DFLY_requirepass=$(cat "$PASS_FILE")
else
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  DFLY_requirepass=$(cat "$PASS_FILE")
  log "first start: made the password in $PASS_FILE."
fi
export DFLY_requirepass
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add PORT "7588"
cred_add PASSWORD "$DFLY_requirepass"
cred_note "Connect with redis://:<PASSWORD>@<your ZimaOS IP>:7588"
cred_note "Also saved in /DATA/AppData/dragonfly/data/.icestore-password"
cred_note "To pick your own, set DFLY_requirepass in the app settings."
/usr/local/lib/icestore/credentials.sh &

exec "$@"
