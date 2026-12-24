#!/bin/sh
# IceStore start script for PikoCI.
#
#   - JWT_SECRET: made once and kept in /data/.icestore-secrets; a value set
#     in the app settings wins (changing it signs everyone out).
#   - ADMIN_PASSWORD: the first password of the admin user. Made once when
#     left blank. PikoCI only applies it while admin still has upstream's
#     default password, so a password changed in the UI is never touched.
#   - DB: SQLite in /data/pikoci.db, unless DB_SYSTEM is set in the app
#     settings (then the DB_* settings are upstream's own).
# Blank variables from ZimaOS are dropped so upstream's defaults apply.
set -eu
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=/data
mkdir -p "$DATA"
SECRETS=$DATA/.icestore-secrets
(umask 077; touch "$SECRETS")

for name in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

if [ -n "${JWT_SECRET:-}" ]; then
  :
else
  ensure_secret JWT_SECRET 32
  JWT_SECRET=$(secret JWT_SECRET)
fi
export JWT_SECRET

if [ -z "${ADMIN_PASSWORD:-}" ]; then
  ensure_secret ADMIN_PASSWORD 9
  ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
  [ -z "${NEW_ADMIN_PASSWORD:-}" ] || log "first start: made the admin password (see the CREDENTIALS box)"
fi

if [ -z "${DB_SYSTEM:-}" ]; then
  export DB_SYSTEM=sqlite
  export DB_NAME="$DATA/pikoci.db"
fi
export PORT=8080

USERS=$(pikoci user-password -u admin -p "$ADMIN_PASSWORD" | tail -n 1)

cred_reset
cred_add URL "http://<your ZimaOS IP>:7564"
cred_add USERNAME admin
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Used only until you change the admin password in PikoCI (Profile)."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/health &

if [ "${1:-server}" = server ]; then
  exec pikoci "$@" --users "$USERS"
fi
exec pikoci "$@"
