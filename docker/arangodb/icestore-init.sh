#!/bin/sh
# IceStore start script for ArangoDB. Runs once per start, as root:
#
#   ARANGO_ROOT_PASSWORD set in the app settings wins; blank means the one in
#   /var/lib/arangodb3/.icestore-secrets.env, made on the first start.
#   ArangoDB only uses it when it makes the database.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/var/lib/arangodb3/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep ARANGO_ROOT_PASSWORD 12
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8349"
cred_add USERNAME root
cred_add PASSWORD "$ARANGO_ROOT_PASSWORD"
cred_note "Only used when the database is made. Change it in the web page later."
cred_note "Also saved in /DATA/AppData/arangodb/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8529/_admin/server/availability &

exec "$@"
