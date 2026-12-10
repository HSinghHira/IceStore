#!/bin/sh
# IceStore start script for Centrifugo. Runs as root, then becomes
# centrifugo (uid 1000), the user upstream's image runs as.
#
#   - Turns on the admin web page (CENTRIFUGO_ADMIN_ENABLED=true).
#   - Each of these is taken from the app settings, or made on the first
#     start and kept in /centrifugo/data/icestore/secrets.env:
#       CENTRIFUGO_ADMIN_PASSWORD   admin page password
#       CENTRIFUGO_ADMIN_SECRET     signs admin page sign-ins
#       CENTRIFUGO_HTTP_API_KEY     key for the server HTTP API
#       CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY  verifies client JWTs
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/centrifugo/data/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
ensure_secret ADMIN_SECRET 32
ensure_secret HTTP_API_KEY 24
ensure_secret HMAC_SECRET_KEY 32
PASSWORD_SET=
if [ -n "${CENTRIFUGO_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else CENTRIFUGO_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD); fi
CENTRIFUGO_ADMIN_SECRET=${CENTRIFUGO_ADMIN_SECRET:-$(secret ADMIN_SECRET)}
CENTRIFUGO_HTTP_API_KEY=${CENTRIFUGO_HTTP_API_KEY:-$(secret HTTP_API_KEY)}
CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY=${CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY:-$(secret HMAC_SECRET_KEY)}
CENTRIFUGO_ADMIN_ENABLED=${CENTRIFUGO_ADMIN_ENABLED:-true}
for v in "$CENTRIFUGO_ADMIN_PASSWORD" "$CENTRIFUGO_ADMIN_SECRET" "$CENTRIFUGO_HTTP_API_KEY" "$CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY"; do
  [ -n "$v" ] || { log "could not make the keys"; exit 1; }
done
export CENTRIFUGO_ADMIN_ENABLED CENTRIFUGO_ADMIN_PASSWORD CENTRIFUGO_ADMIN_SECRET \
  CENTRIFUGO_HTTP_API_KEY CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: admin=$CENTRIFUGO_ADMIN_ENABLED pass_len=${#CENTRIFUGO_ADMIN_PASSWORD} api_len=${#CENTRIFUGO_HTTP_API_KEY}"
  exit 0
fi

chown -R 1000:1000 /centrifugo/data

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7217"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in CENTRIFUGO_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$CENTRIFUGO_ADMIN_PASSWORD"
fi
cred_note "HTTP API key and the client token HMAC key are in"
cred_note "/DATA/AppData/centrifugo/data/icestore/secrets.env (or the app settings)."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8000/" &

exec setpriv --reuid=1000 --regid=1000 --init-groups "$@"
