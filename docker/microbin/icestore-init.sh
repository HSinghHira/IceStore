#!/bin/sh
# IceStore start script for MicroBin. Upstream's admin password defaults to
# m1cr0b1n, the same for every install. This script makes one per install,
# keeps it in the data folder (/app/microbin_data/icestore), shows it in the
# CREDENTIALS banner, and then starts microbin.
#
#   - MICROBIN_ADMIN_PASSWORD set (app settings): used as is.
#     Blank: /app/microbin_data/icestore/admin_password, made on first start.
#   - MICROBIN_ADMIN_USERNAME blank: admin.
set -eu

DATA=${MICROBIN_DATA_DIR:-microbin_data}
case $DATA in /*) ;; *) DATA=/app/$DATA ;; esac
STATE=$DATA/icestore
log() { echo "[icestore] $*"; }

mkdir -p "$STATE"
umask 077

rand() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$1"; }

[ -n "${MICROBIN_ADMIN_USERNAME:-}" ] || MICROBIN_ADMIN_USERNAME=admin
PASSWORD_SET=${MICROBIN_ADMIN_PASSWORD:-}
if [ -z "$PASSWORD_SET" ]; then
  if [ ! -s "$STATE/admin_password" ]; then
    rand 20 > "$STATE/admin_password.tmp"
    mv "$STATE/admin_password.tmp" "$STATE/admin_password"
    log "first start: made the admin password in $STATE/admin_password"
  fi
  MICROBIN_ADMIN_PASSWORD=$(cat "$STATE/admin_password")
fi
export MICROBIN_ADMIN_USERNAME MICROBIN_ADMIN_PASSWORD

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7358/admin"
cred_add USERNAME "$MICROBIN_ADMIN_USERNAME"
if [ -z "$PASSWORD_SET" ]; then
  cred_add PASSWORD "$MICROBIN_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/microbin/data/icestore/admin_password"
else
  cred_note "Sign in with the MICROBIN_ADMIN_PASSWORD from the app settings."
fi
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${MICROBIN_PORT:-8080}/" &

exec "$@"
