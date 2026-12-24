#!/bin/sh
# IceStore start script for Warpgate.
#   - First start (no /data/warpgate.yaml): runs `warpgate unattended-setup`
#     with the web page on 7719 and SSH on 7720 (the same numbers as the
#     published ports, so the links Warpgate shows work). The admin password
#     is WARPGATE_ADMIN_PASSWORD from the app settings, or a random one,
#     saved in /data/.admin-password.
#   - Later starts: the existing config is used as it is. Change the admin
#     password in Warpgate itself.
set -eu

CFG=/data/warpgate.yaml
PASS_FILE=/data/.admin-password
log() { echo "[icestore] $*"; }

mkdir -p /data
umask 077
if [ ! -s "$CFG" ]; then
  if [ -n "${WARPGATE_ADMIN_PASSWORD:-}" ]; then
    printf '%s' "$WARPGATE_ADMIN_PASSWORD" > "$PASS_FILE"
  else
    head -c 18 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE"
  fi
  log "first start: setting Warpgate up in /data"
  WARPGATE_ADMIN_PASSWORD=$(cat "$PASS_FILE") /usr/local/bin/warpgate unattended-setup \
    --data-path /data --http-port 7719 --ssh-port 7720 --record-sessions
fi
unset WARPGATE_ADMIN_PASSWORD

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "https://<your ZimaOS IP>:7719/@warpgate"
cred_add USERNAME admin
if [ -s "$PASS_FILE" ]; then
  cred_add PASSWORD "$(cat "$PASS_FILE")"
  cred_note "Set on the first start. If you changed it in Warpgate since, use your own."
fi
# Its web port is https with its own certificate, which busybox wget refuses,
# so the banner waits a fixed 20 seconds instead of probing it.
/usr/local/lib/icestore/credentials.sh &

exec "$@"
