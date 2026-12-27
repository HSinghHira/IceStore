#!/bin/sh
# IceStore start script for Apache CouchDB (the image's entrypoint; runs as root):
#
#   - COUCHDB_PASSWORD set in the app settings wins; blank means the one in
#     /opt/couchdb/data/.icestore-secrets.env, made on first start
#   - COUCHDB_USER blank means admin
#   - then upstream's /docker-entrypoint.sh runs, unchanged
set -eu

SECRETS=/opt/couchdb/data/.icestore-secrets.env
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
[ -n "${COUCHDB_PASSWORD:-}" ] || COUCHDB_PASSWORD=$(secret PASSWORD)
export COUCHDB_PASSWORD
export COUCHDB_USER="${COUCHDB_USER:-admin}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:8219/_utils"
cred_add USERNAME "$COUCHDB_USER"
cred_add PASSWORD "$COUCHDB_PASSWORD"
cred_note "Also saved in /DATA/AppData/couchdb/data/.icestore-secrets.env"
cred_note "The password is set on the first start only; change it later in Fauxton."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:5984/_up" &

exec /docker-entrypoint.sh "$@"
