#!/bin/sh
# IceStore start script for RabbitMQ (the image's entrypoint; runs as root):
#
#   - RABBITMQ_DEFAULT_PASS set in the app settings wins; blank means the one
#     in /var/lib/rabbitmq/.icestore-secrets.env, made on first start (the
#     image's guest login only works from inside the container)
#   - RABBITMQ_DEFAULT_USER blank means admin
#   - then upstream's docker-entrypoint.sh runs, unchanged
set -eu

SECRETS=/var/lib/rabbitmq/.icestore-secrets.env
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
umask 022
[ -n "${RABBITMQ_DEFAULT_PASS:-}" ] || RABBITMQ_DEFAULT_PASS=$(secret PASSWORD)
export RABBITMQ_DEFAULT_PASS
export RABBITMQ_DEFAULT_USER="${RABBITMQ_DEFAULT_USER:-admin}"
chown rabbitmq:rabbitmq "$SECRETS" 2>/dev/null || true

cred_reset
cred_add URL "http://<your ZimaOS IP>:8220"
cred_add USERNAME "$RABBITMQ_DEFAULT_USER"
cred_add PASSWORD "$RABBITMQ_DEFAULT_PASS"
cred_note "Also saved in /DATA/AppData/rabbitmq/data/.icestore-secrets.env"
cred_note "Set on the first start only; change it later in the management page."
CRED_DELAY=40 /usr/local/lib/icestore/credentials.sh &

exec docker-entrypoint.sh "$@"
