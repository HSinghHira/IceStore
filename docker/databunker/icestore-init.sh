#!/bin/sh
# IceStore start script for Databunker (busybox sh, runs as root).
#
#   - first start (no databunker.db): `databunker -init` makes the database,
#     the master key and the root API token; both are saved to
#     /databunker/data/.masterkey and .roottoken (mode 600).
#   - every start: DATABUNKER_MASTERKEY from the app settings wins; otherwise
#     the saved key is handed over with DATABUNKER_MASTERKEY_FILE.
#   - a CREDENTIALS box shows the address and the root token.
set -eu

D=/databunker/data
DB=$D/databunker.db
CONF=/databunker/conf/databunker.yaml
log() { echo "[icestore] $*"; }

mkdir -p "$D" /tmp
umask 077
if [ ! -f "$DB" ]; then
  log "first start: making the database, the master key and the root token"
  [ -z "${AIO_DRY_RUN:-}" ] || exit 0
  /databunker/bin/databunker -init -db "$DB" -conf "$CONF" > /tmp/init.txt 2>&1 || true
  sed -e 's/^\(.*Master key: \).*/\1****/' -e 's/^\(.*API Root token: \).*/\1****/' /tmp/init.txt
  KEY=$(sed -n 's/.*Master key: \([0-9a-fA-F]\{16,\}\).*/\1/p' /tmp/init.txt | head -n 1)
  TOKEN=$(sed -n 's/.*API Root token: \([^ ]*\).*/\1/p' /tmp/init.txt | head -n 1)
  rm -f /tmp/init.txt
  [ -f "$DB" ] || { log "could not make the database"; sleep 60; exit 1; }
  [ -z "${DATABUNKER_MASTERKEY:-}" ] && [ -n "$KEY" ] && printf '%s' "$KEY" > "$D/.masterkey"
  [ -n "$TOKEN" ] && [ "$TOKEN" != "****" ] && printf '%s' "$TOKEN" > "$D/.roottoken"
fi
umask 022

if [ -n "${DATABUNKER_MASTERKEY:-}" ]; then
  export DATABUNKER_MASTERKEY
  unset DATABUNKER_MASTERKEY_FILE
elif [ -s "$D/.masterkey" ]; then
  unset DATABUNKER_MASTERKEY
  export DATABUNKER_MASTERKEY_FILE="$D/.masterkey"
else
  log "no master key: set DATABUNKER_MASTERKEY in the app settings to the key of this database"
  sleep 60
  exit 1
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7609"
if [ -s "$D/.roottoken" ]; then
  cred_add "ROOT TOKEN" "$(cat "$D/.roottoken")"
  cred_note "Sign in to the admin page with the root token. Keep it and /databunker/data/.masterkey safe: without the key the data cannot be read"
else
  cred_note "The root token was set by you (DATABUNKER_ROOTTOKEN) or made before IceStore kept it"
fi
sh /usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/status &

exec /databunker/bin/databunker -start -db "$DB" -conf "$CONF"
