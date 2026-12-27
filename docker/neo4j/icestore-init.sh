#!/bin/sh
# IceStore start script for Neo4j. Runs once per start, as root:
#
#   NEO4J_AUTH set in the app settings (neo4j/password, or none) wins; blank
#   means neo4j and the password in /data/.icestore-secrets.env, made on the
#   first start. Neo4j only uses it when it makes the database.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/data/.icestore-secrets.env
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
if [ -z "${NEO4J_AUTH:-}" ]; then
  keep NEO4J_PASSWORD 12
  NEO4J_AUTH="neo4j/$NEO4J_PASSWORD"
  unset NEO4J_PASSWORD
fi
export NEO4J_AUTH
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add BROWSER "http://<your ZimaOS IP>:8347"
cred_add "CONNECT URL" "neo4j://<your ZimaOS IP>:8348"
cred_add USERNAME "${NEO4J_AUTH%%/*}"
cred_add PASSWORD "${NEO4J_AUTH#*/}"
cred_note "Only used when the database is made. Change it later with ALTER CURRENT USER."
cred_note "Also saved in /DATA/AppData/neo4j/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:7474/ &

exec "$@"
