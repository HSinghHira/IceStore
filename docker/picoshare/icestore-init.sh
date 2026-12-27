#!/bin/sh
# IceStore start script for PicoShare. Runs once per start:
#
#   - PS_SHARED_SECRET: set in the app settings wins; blank means the one in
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
if [ -n "${PS_SHARED_SECRET:-}" ]; then
  :
elif [ -s "$PASS_FILE" ]; then
  PS_SHARED_SECRET=$(cat "$PASS_FILE")
else
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  PS_SHARED_SECRET=$(cat "$PASS_FILE")
  log "first start: made the password in $PASS_FILE."
fi
export PS_SHARED_SECRET
umask 022

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:7579"
cred_add PASSWORD "$PS_SHARED_SECRET"
cred_note "Also saved in /DATA/AppData/picoshare/data/.icestore-password"
cred_note "To pick your own, set PS_SHARED_SECRET in the app settings."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:4001/ &

exec "$@"
