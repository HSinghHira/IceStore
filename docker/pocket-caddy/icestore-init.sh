#!/bin/sh
# IceStore start script for Pocket-Caddy.
#
#   - POCKET_CADDY_SECRET_KEY made once and kept in /data/icestore/secrets.env
#     (it encrypts the saved Caddy and Pocket ID credentials, so it must
#     never change).
#   - /data is given to the image's `node` user, then the app runs as it.
#   - Every blank variable is dropped, so the default is used.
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
ensure_secret POCKET_CADDY_SECRET_KEY 32
POCKET_CADDY_SECRET_KEY=${POCKET_CADDY_SECRET_KEY:-$(secret POCKET_CADDY_SECRET_KEY)}
[ "${#POCKET_CADDY_SECRET_KEY}" -ge 16 ] || { log "POCKET_CADDY_SECRET_KEY must be at least 16 characters"; exit 1; }
export POCKET_CADDY_SECRET_KEY
export APP_ADDR=:8080 APP_DATA_DIR=/data

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: key_len=${#POCKET_CADDY_SECRET_KEY}"
  exit 0
fi

chown -R node:node /data
chown root:root "$DATA" "$SECRETS"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7245"
cred_note "Open that address from your home network and finish the Setup wizard."
cred_note "Then set the public address under Settings, Public domain."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/api/health" &

exec setpriv --reuid=node --regid=node --init-groups "$@"
