#!/bin/sh
# IceStore start script for marimo (the image's entrypoint; runs as root):
#
#   - MARIMO_PASSWORD set in the app settings wins; blank means the one in
#     /app/notebooks/.icestore-secrets.env, made on first start
#   - runs `marimo edit` on the notebooks folder, with that password
set -eu

DIR=/app/notebooks
SECRETS=$DIR/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DIR"
umask 077
touch "$SECRETS"
ensure_secret PASSWORD 12
umask 022
[ -n "${MARIMO_PASSWORD:-}" ] || MARIMO_PASSWORD=$(secret PASSWORD)

cred_reset
cred_add URL "http://<your ZimaOS IP>:8111"
cred_add PASSWORD "$MARIMO_PASSWORD"
cred_note "Also saved in /DATA/AppData/marimo/notebooks/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh &

cd "$DIR"
exec marimo edit --host 0.0.0.0 -p 8080 --token-password "$MARIMO_PASSWORD" --skip-update-check "$@" "$DIR"
