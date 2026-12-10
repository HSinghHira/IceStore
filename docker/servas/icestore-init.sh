#!/bin/sh
# IceStore start script for Servas.
#
#   - APP_KEY made once and kept in /app/database/sqlite/icestore/secrets.env,
#     so sign-ins and stored data stay readable.
#   - Every blank variable is dropped, so the default is used.
#   - Upstream's entrypoint then migrates the database and starts FrankenPHP.
set -eu

DATA=${ICESTORE_DATA:-/app/database/sqlite/icestore}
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
# 16 random bytes as 32 hex characters: the 32-character key AES-256 needs.
ensure_secret APP_KEY 16
APP_KEY=${APP_KEY:-$(secret APP_KEY)}
[ -n "$APP_KEY" ] || { log "could not make APP_KEY"; exit 1; }
APP_URL=${APP_URL:-http://localhost}
export APP_KEY APP_URL

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: key_len=${#APP_KEY}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7243/register"
cred_note "Open that address and make your account."
cred_note "Then set SERVAS_ENABLE_REGISTRATION to false so nobody else can sign up."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:80/login" &

exec "$@"
