#!/bin/sh
# IceStore start script for doccano (the image's entrypoint; runs as root):
#
#   - SECRET_KEY: made on first start, kept in /data/.icestore-secrets.env
#     (the image's change-me-in-production is never used)
#   - ADMIN_PASSWORD set in the app settings wins; blank means the one made
#     on first start
#   - /data is handed to the doccano user, then run.sh runs as that user
set -eu

SECRETS=/data/.icestore-secrets.env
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

make_secret SECRET_KEY 32
make_secret PASSWORD 12
umask 022
if [ -z "${SECRET_KEY:-}" ] || [ "$SECRET_KEY" = "change-me-in-production" ]; then
  SECRET_KEY=$(secret SECRET_KEY)
fi
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret PASSWORD)
export SECRET_KEY ADMIN_PASSWORD
export ADMIN_USERNAME="${ADMIN_USERNAME:-admin}"
export ADMIN_EMAIL="${ADMIN_EMAIL:-admin@example.com}"
chown -R doccano /data

cred_reset
cred_add URL "http://<your ZimaOS IP>:8228"
cred_add USERNAME "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Also saved in /DATA/AppData/doccano/data/.icestore-secrets.env"
CRED_DELAY=40 /usr/local/lib/icestore/credentials.sh &

exec setpriv --reuid=doccano --regid="$(id -g doccano)" --init-groups "$@"
