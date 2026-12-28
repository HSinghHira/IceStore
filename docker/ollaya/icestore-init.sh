#!/bin/sh
# IceStore start script for Ollaya. Runs once per start, as root.
#
#   OLLAYA_API_KEY set in the app settings wins; blank means the one in
#   /home/ollaya/.ollaya/.icestore-secrets.env, made on the first start. Set
#   OLLAYA_API_KEY to none to run without a key.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/home/ollaya/.ollaya/.icestore-secrets.env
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
keep OLLAYA_API_KEY 24
[ "$OLLAYA_API_KEY" != "none" ] || unset OLLAYA_API_KEY
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add API_URL "http://<your ZimaOS IP>:8400"
cred_add API_KEY "${OLLAYA_API_KEY:-none}"
cred_note "Also saved in /DATA/AppData/ollaya/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:11435/ &

exec "$@"
