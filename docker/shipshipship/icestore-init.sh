#!/bin/sh
# IceStore start script for ShipShipShip. Runs as root, once per start:
# makes ADMIN_PASSWORD and JWT_SECRET on the first start, keeps them in
# /app/data/icestore-secrets.env and shows the sign-in in the CREDENTIALS
# box of the log. Values you set yourself win.
set -eu

SECRETS=/app/data/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /app/data
(umask 077; touch "$SECRETS")

# lib.sh's ensure_secret needs openssl, which this image lacks.
gen() {
  grep -q "^$1=" "$SECRETS" && return 0
  printf '%s=%s\n' "$1" "$(head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
}
gen ADMIN_PASSWORD_GEN 9
gen JWT_SECRET_GEN 32
[ -n "${ADMIN_USERNAME:-}" ] || ADMIN_USERNAME=admin
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET_GEN)
[ -n "$ADMIN_PASSWORD" ] && [ -n "$JWT_SECRET" ] || { log "could not make the secrets"; exit 1; }
[ -n "${BASE_URL:-}" ] || unset BASE_URL
export ADMIN_USERNAME ADMIN_PASSWORD JWT_SECRET GIN_MODE=${GIN_MODE:-release}

cred_reset
cred_add "ADMIN PAGE" "http://<your ZimaOS IP>:7943/admin"
cred_add USER "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/admin &

cd /app
exec "$@"
