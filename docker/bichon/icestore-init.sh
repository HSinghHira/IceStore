#!/bin/sh
# IceStore start script for Bichon.
#
#   - BICHON_ENCRYPT_PASSWORD made once and kept in /data/icestore/secrets.env.
#     It encrypts the saved mail-account passwords: lose it and they must be
#     typed again.
#   - Every blank variable is dropped, so the default is used.
#   - The admin password is set in the browser on the first sign-in.
set -eu

DATA=${ICESTORE_DATA:-/data/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret BICHON_ENCRYPT_PASSWORD 24
BICHON_ENCRYPT_PASSWORD=${BICHON_ENCRYPT_PASSWORD:-$(secret BICHON_ENCRYPT_PASSWORD)}
[ -n "$BICHON_ENCRYPT_PASSWORD" ] || { log "could not make BICHON_ENCRYPT_PASSWORD"; exit 1; }
export BICHON_ENCRYPT_PASSWORD

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: encrypt_len=${#BICHON_ENCRYPT_PASSWORD}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7231"
cred_add USER "admin"
cred_add PASSWORD "admin@bichon (only for the first sign-in)"
cred_note "Bichon then asks you for a new admin password. Do this right away."
cred_note "The encryption key is in /DATA/AppData/bichon/data/icestore/secrets.env"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${BICHON_HTTP_PORT:-15630}/api/status" &

exec "$@"
