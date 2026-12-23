#!/bin/sh
# IceStore start script for Surmai. Upstream makes its first admin (an app
# user and a PocketBase superuser) from SURMAI_ADMIN_EMAIL and
# SURMAI_ADMIN_PASSWORD on the very first start, and its example compose file
# ships a fixed password. This script makes a password per install instead,
# keeps it in /pb_data/icestore, shows it in the CREDENTIALS banner, and then
# hands over to upstream's /pb/litestream-init.sh.
#
#   - SURMAI_ADMIN_PASSWORD set (app settings): used as is.
#     Blank: the one in /pb_data/icestore/admin_password, made on first start.
#   - SURMAI_ADMIN_EMAIL blank: admin@surmai.local.
set -eu

DATA=${PB_DATA_DIRECTORY:-/pb_data}
STATE=$DATA/icestore
log() { echo "[icestore] $*"; }

mkdir -p "$STATE"
umask 077

rand() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c "$1"; }

[ -n "${SURMAI_ADMIN_EMAIL:-}" ] || SURMAI_ADMIN_EMAIL=admin@surmai.local
PASSWORD_SET=${SURMAI_ADMIN_PASSWORD:-}
if [ -z "$PASSWORD_SET" ]; then
  if [ ! -s "$STATE/admin_password" ]; then
    rand 20 > "$STATE/admin_password.tmp"
    mv "$STATE/admin_password.tmp" "$STATE/admin_password"
    log "first start: made the admin password in $STATE/admin_password"
  fi
  SURMAI_ADMIN_PASSWORD=$(cat "$STATE/admin_password")
fi
# The account is made once, by a migration on the first start. Remember what
# it was made with, so the banner keeps showing the login that works.
[ -s "$STATE/first_login" ] || printf '%s\n%s\n' "$SURMAI_ADMIN_EMAIL" "$SURMAI_ADMIN_PASSWORD" > "$STATE/first_login"
export SURMAI_ADMIN_EMAIL SURMAI_ADMIN_PASSWORD

# ---- CREDENTIALS banner (docker/_common) ----
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
FIRST_EMAIL=$(sed -n 1p "$STATE/first_login")
FIRST_PASS=$(sed -n 2p "$STATE/first_login")
cred_reset
cred_add URL "http://<your ZimaOS IP>:7352"
cred_add EMAIL "$FIRST_EMAIL"
cred_add PASSWORD "$FIRST_PASS"
cred_note "The same login opens the PocketBase admin at /_/"
if [ "$FIRST_EMAIL" != "$SURMAI_ADMIN_EMAIL" ] || [ "$FIRST_PASS" != "$SURMAI_ADMIN_PASSWORD" ]; then
  cred_note "SURMAI_ADMIN_EMAIL or SURMAI_ADMIN_PASSWORD changed after the account was made, so they aren't used. Change it inside Surmai."
elif [ -z "$PASSWORD_SET" ]; then
  cred_note "Also saved in /DATA/AppData/surmai/data/icestore/admin_password"
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/api/health &

exec "$@"
