#!/bin/sh
# IceStore start script for LiftTrace. Keeps this install's JWT_SECRET in
# /data/db/.icestore-secrets.env (made on the first start). A JWT_SECRET set
# in the app settings wins. Changing it signs everyone out and makes saved
# OIDC client secrets unreadable unless TOKEN_ENC_KEY is set. Then upstream's
# entrypoint (which reads *_FILE secrets) runs the server.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /data/db /data/uploads
SECRETS=/data/db/.icestore-secrets.env
umask 077
touch "$SECRETS"
ensure_secret JWT_SECRET 32
umask 022
if [ -n "${NEW_JWT_SECRET:-}" ]; then
  log "first start: made this install's JWT secret (data/db/.icestore-secrets.env). Back it up with the rest of the folder."
fi

# Empty variables from the app settings mean "use the default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

if [ -z "${JWT_SECRET:-}" ] && [ -z "${JWT_SECRET_FILE:-}" ]; then
  JWT_SECRET=$(secret JWT_SECRET)
  [ -n "$JWT_SECRET" ] || { log "could not make the JWT secret"; exit 1; }
  export JWT_SECRET
fi

exec /usr/local/bin/docker-entrypoint.sh "$@"
