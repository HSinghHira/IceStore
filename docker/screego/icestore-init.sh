#!/bin/sh
# IceStore start script for Screego. Runs as root, then starts upstream's
# /screego with the command given (serve).
#
#   - /data/secrets.env: SCREEGO_SECRET (signs login cookies, so logins
#     survive restarts) and the "admin" password, made on first start.
#   - /data/users: the login file Screego reads (name:bcrypt hash). The admin
#     line is written once; add more lines with `screego hash`.
#   - Blank settings are dropped so Screego uses its own default (ZimaOS
#     passes settings left empty as empty strings).
#   - SCREEGO_EXTERNAL_IP: while it is still [ZIMAOS-IP-ADDRESS], Screego
#     starts with 127.0.0.1 and the log says what to set (TURN then only
#     works on this machine).
set -eu

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
# No openssl in this image: lib.sh's ensure_secret only needs `rand -hex N`.
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\(SCREEGO_[A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret SCREEGO_SECRET 32
ensure_secret ADMIN_PASSWORD 8
export SCREEGO_SECRET="${SCREEGO_SECRET:-$(secret SCREEGO_SECRET)}"

USERS=${SCREEGO_USERS_FILE:-$DATA/users}
export SCREEGO_USERS_FILE=$USERS
if [ ! -s "$USERS" ] && [ -z "${AIO_DRY_RUN:-}" ]; then
  (umask 077; /screego hash --name admin --pass "$(secret ADMIN_PASSWORD)" > "$USERS")
  log "first start: made the login admin (in $USERS)"
fi

case ${SCREEGO_EXTERNAL_IP:-} in
  ""|*"ZIMAOS-IP-ADDRESS"*)
    log "SCREEGO_EXTERNAL_IP is not set: put your ZimaOS IP in it in the app settings. Until then TURN (the relay for viewers who can't connect directly) only works on this machine."
    export SCREEGO_EXTERNAL_IP=127.0.0.1 ;;
esac
# TURN listens on 7163 and hands out relay ports 7164-7173: the compose file
# publishes exactly these, as the same numbers, so viewers reach them.
export SCREEGO_TURN_ADDRESS=0.0.0.0:7163
export SCREEGO_TURN_PORT_RANGE=7164:7173

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: SCREEGO_EXTERNAL_IP=$SCREEGO_EXTERNAL_IP USERS=$USERS"
  exit 0
fi

cred_reset
cred_add USER admin
if grep -q '^admin:' "$USERS" 2>/dev/null; then
  cred_add PASSWORD "$(secret ADMIN_PASSWORD)"
fi
cred_note "Screen sharing needs https: open Screego through your https reverse proxy. The login is needed for TURN (SCREEGO_AUTH_MODE=turn) or for everything (all)."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:5050/health" &

exec /screego "$@"
