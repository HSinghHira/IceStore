#!/bin/bash
# IceStore start script for Calibre-Web (linuxserver image). Runs before
# s6-overlay's /init.
#
#   - CW_ADMIN_PASSWORD from the app settings, or one made on the first
#     start and kept in /config/icestore/secrets.env. The s6 oneshot
#     init-icestore-admin gives it to the user admin once.
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/config/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -z "${!v}" ] && unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
PASSWORD_SET=
if [ -n "${CW_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else CW_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD); fi
[ -n "$CW_ADMIN_PASSWORD" ] || { log "could not make the password"; exit 1; }
export CW_ADMIN_PASSWORD

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: pass_len=${#CW_ADMIN_PASSWORD}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7222"
cred_add USER admin
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in CW_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$CW_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/calibre-web/config/icestore/secrets.env"
fi
cred_note "First time: set the Calibre library folder to /books."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8083/" &

exec /init "$@"
