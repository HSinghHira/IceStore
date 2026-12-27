#!/bin/sh
# IceStore start script for Apache Jena Fuseki. Runs once per start, as root:
#
#   ADMIN_PASSWORD set in the app settings wins; blank means the one in
#   /fuseki-base/databases/.icestore-secrets.env, made on the first start.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/fuseki-base/databases/.icestore-secrets.env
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
keep ADMIN_PASSWORD 12
chown -R 9008:9008 /fuseki-base 2>/dev/null || true

cred_reset
cred_add URL "http://<your ZimaOS IP>:8350"
cred_add USERNAME admin
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Also saved in /DATA/AppData/fuseki/databases/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3030/$/ping &

cd /jena-fuseki
exec "$@"
