#!/bin/sh
# IceStore start script for Reposilite (the image's entrypoint; runs as root):
#
#   - adds a manager token (--token name:secret) on every start, so the
#     dashboard can be opened; ICESTORE_TOKEN_SECRET set in the app settings
#     wins, blank means the one in /app/data/.icestore-secrets.env
#   - then upstream's /app/entrypoint.sh runs, unchanged
set -eu

SECRETS=/app/data/.icestore-secrets.env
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

make_secret TOKEN_SECRET 16
umask 022
[ -n "${ICESTORE_TOKEN_SECRET:-}" ] || ICESTORE_TOKEN_SECRET=$(secret TOKEN_SECRET)
name="${ICESTORE_TOKEN_NAME:-zima}"
export REPOSILITE_OPTS="${REPOSILITE_OPTS:-} --token $name:$ICESTORE_TOKEN_SECRET"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8226"
cred_add TOKEN_NAME "$name"
cred_add TOKEN_SECRET "$ICESTORE_TOKEN_SECRET"
cred_note "Sign in to the dashboard with the token name and secret."
cred_note "Also saved in /DATA/AppData/reposilite/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/" &

exec /app/entrypoint.sh "$@"
