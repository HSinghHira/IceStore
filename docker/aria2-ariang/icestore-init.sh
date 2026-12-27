#!/bin/sh
# IceStore start script for Aria2 with AriaNg (the image's entrypoint; runs as root):
#
#   - BASIC_AUTH_PASSWORD and RPC_SECRET set in the app settings win; blank
#     means the ones in /aria2/conf/.icestore-secrets.env, made on first start
#   - the RPC secret is put into the web page (behind the login), so the
#     page connects by itself
#   - then upstream's ./start.sh runs, unchanged
set -eu

SECRETS=/aria2/conf/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"
# make_secret NAME BYTES: a random hex value, made once and kept in $SECRETS.
# (Plain /dev/urandom: not every image has openssl.)
make_secret() {
  if ! grep -q "^$1=" "$SECRETS"; then
    echo "$1=$(head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
    log "made $1"
  fi
}

make_secret PASSWORD 12
make_secret RPC_SECRET 16
umask 022
[ -n "${BASIC_AUTH_PASSWORD:-}" ] || BASIC_AUTH_PASSWORD=$(secret PASSWORD)
[ -n "${RPC_SECRET:-}" ] || RPC_SECRET=$(secret RPC_SECRET)
export BASIC_AUTH_PASSWORD RPC_SECRET
export BASIC_AUTH_USERNAME="${BASIC_AUTH_USERNAME:-zima}"
export EMBED_RPC_SECRET="${EMBED_RPC_SECRET:-1}"
cp /usr/local/caddy/Caddyfile.icestore /usr/local/caddy/Caddyfile

cred_reset
cred_add URL "http://<your ZimaOS IP>:8229"
cred_add USERNAME "$BASIC_AUTH_USERNAME"
cred_add PASSWORD "$BASIC_AUTH_PASSWORD"
cred_note "Also saved in /DATA/AppData/aria2-ariang/conf/.icestore-secrets.env"
CRED_DELAY=15 /usr/local/lib/icestore/credentials.sh &

cd /aria2
exec ./start.sh "$@"
