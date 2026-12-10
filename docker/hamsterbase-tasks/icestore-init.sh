#!/bin/sh
# IceStore start script for HamsterBase Tasks.
#
#   - AUTH_TOKEN made once and kept in /app/data/icestore/secrets.env, so
#     devices that sync with this server keep working after a restart.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/app/data/icestore}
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
ensure_secret AUTH_TOKEN 24
AUTH_TOKEN=${AUTH_TOKEN:-$(secret AUTH_TOKEN)}
[ -n "$AUTH_TOKEN" ] || { log "could not make AUTH_TOKEN"; exit 1; }
export AUTH_TOKEN

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: token_len=${#AUTH_TOKEN}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7239"
cred_add "Sync token" "$AUTH_TOKEN"
cred_note "Your tasks live in your browser. To sync devices, add this server"
cred_note "address and the sync token in the app's sync settings."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:3000/" &

exec "$@"
