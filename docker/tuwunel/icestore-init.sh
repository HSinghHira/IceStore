#!/bin/sh
# IceStore start script for Tuwunel. Runs as root (as upstream does), then
# starts the server.
#
#   - TUWUNEL_SERVER_NAME must be set (your domain, or your ZimaOS IP and
#     port). It is part of every user and room ID and can never change, so
#     the server does not start while it still has [ZIMAOS-IP-ADDRESS].
#   - /var/lib/tuwunel/icestore/secrets.env: the registration token, made on
#     first start. Registration is on, but only with that token. A token set
#     in the app settings wins.
#   - Every blank variable is dropped, so Tuwunel's default is used.
set -eu

DATA=${ICESTORE_DATA:-/var/lib/tuwunel/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do unset "$v"; done

name=${TUWUNEL_SERVER_NAME:-}
case $name in
  ""|*ZIMAOS-IP-ADDRESS*)
    log "TUWUNEL_SERVER_NAME is not set. In the app settings, set it to your domain (like matrix.example.com) or to your ZimaOS IP and port (like 192.168.1.20:7192). It can never change later. Waiting..."
    [ -n "${AIO_DRY_RUN:-}" ] && exit 0
    sleep 300
    exit 1 ;;
  http://*|https://*)
    log "TUWUNEL_SERVER_NAME is a name, not an address: leave out http:// or https://"
    [ -n "${AIO_DRY_RUN:-}" ] && exit 0
    sleep 60
    exit 1 ;;
esac

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret REGISTRATION_TOKEN 12
TOKEN_SET=
if [ -n "${TUWUNEL_REGISTRATION_TOKEN:-}" ]; then TOKEN_SET=1; else TUWUNEL_REGISTRATION_TOKEN=$(secret REGISTRATION_TOKEN); fi
[ -n "$TUWUNEL_REGISTRATION_TOKEN" ] || { log "could not make the registration token"; exit 1; }
export TUWUNEL_REGISTRATION_TOKEN
export TUWUNEL_ALLOW_REGISTRATION=${TUWUNEL_ALLOW_REGISTRATION:-true}
export TUWUNEL_DATABASE_PATH=/var/lib/tuwunel
export TUWUNEL_ADDRESS=${TUWUNEL_ADDRESS:-0.0.0.0}
export TUWUNEL_PORT=6167

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: server_name=$name token_len=${#TUWUNEL_REGISTRATION_TOKEN}"
  exit 0
fi

cred_reset
cred_add HOMESERVER "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7192")"
cred_add SERVER_NAME "$name"
if [ -n "$TOKEN_SET" ]; then
  cred_add REGISTRATION_TOKEN "(the one you set in TUWUNEL_REGISTRATION_TOKEN)"
else
  cred_add REGISTRATION_TOKEN "$TUWUNEL_REGISTRATION_TOKEN"
fi
cred_note "Sign up in a Matrix app (like Element) with this homeserver and token. The first account becomes the server admin."
cred_note "Saved in /DATA/AppData/tuwunel/data/icestore/secrets.env"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:6167/_matrix/client/versions" &

exec "$@"
