#!/bin/sh
# IceStore start script for Offen Fair Web Analytics.
#
#   - OFFEN_SECRET made once and kept in /var/opt/offen/icestore/secrets.env,
#     so sign-ins last across restarts.
#   - The data folder is handed to the offen user, then offen runs as it.
#   - Every blank variable is dropped, so the default is used.
#   - The first account is made in the browser at /setup/.
set -eu

DATA=${ICESTORE_DATA:-/var/opt/offen/icestore}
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
ensure_secret OFFEN_SECRET 16
OFFEN_SECRET=${OFFEN_SECRET:-$(secret OFFEN_SECRET)}
[ -n "$OFFEN_SECRET" ] || { log "could not make OFFEN_SECRET"; exit 1; }
export OFFEN_SECRET

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret_len=${#OFFEN_SECRET}"
  exit 0
fi

chown -R offen:offen /var/opt/offen

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7226/setup/"
cred_note "Open that address once to make your account (name, email and password)."
cred_note "After that, sign in at http://[ZIMAOS-IP-ADDRESS]:7226/login/"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${OFFEN_SERVER_PORT:-8080}/healthz" &

exec su-exec offen:offen "$@"
