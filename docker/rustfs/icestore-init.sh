#!/bin/sh
# IceStore start script for RustFS (the image's entrypoint; runs as root):
#
#   - RUSTFS_SECRET_KEY set in the app settings wins; blank means the one in
#     /data/.icestore-secrets.env, made on first start (never the image's
#     rustfsadmin default)
#   - RUSTFS_ACCESS_KEY blank means zima
#   - /data and /logs are handed to the rustfs user, then upstream's
#     entrypoint runs as that user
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

make_secret SECRET_KEY 16
umask 022
[ -n "${RUSTFS_SECRET_KEY:-}" ] || RUSTFS_SECRET_KEY=$(secret SECRET_KEY)
export RUSTFS_SECRET_KEY
export RUSTFS_ACCESS_KEY="${RUSTFS_ACCESS_KEY:-zima}"
mkdir -p /logs
chown -R 10001:10001 /data /logs

cred_reset
cred_add URL "http://<your ZimaOS IP>:8224/rustfs/console/"
cred_add ACCESS_KEY "$RUSTFS_ACCESS_KEY"
cred_add SECRET_KEY "$RUSTFS_SECRET_KEY"
cred_note "S3 API: http://<your ZimaOS IP>:8225"
cred_note "Also saved in /DATA/AppData/rustfs/data/.icestore-secrets.env"
CRED_DELAY=20 /usr/local/lib/icestore/credentials.sh &

exec setpriv --reuid=10001 --regid=10001 --init-groups /etc/rustfs/entrypoint.sh "$@"
