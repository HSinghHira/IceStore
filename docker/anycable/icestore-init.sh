#!/bin/sh
# IceStore start script for AnyCable. Runs once per start, as root.
#
#   ANYCABLE_SECRET set in the app settings wins; blank means the one in
#   /data/.icestore-secrets.env, made on the first start. ANYCABLE_HOST blank
#   means 0.0.0.0, ANYCABLE_NORPC blank means true (standalone),
#   ANYCABLE_BROADCAST_ADAPTER blank means http.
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
keep ANYCABLE_SECRET 32
[ -n "${ANYCABLE_HOST:-}" ] || ANYCABLE_HOST="0.0.0.0"
export ANYCABLE_HOST
[ -n "${ANYCABLE_NORPC:-}" ] || ANYCABLE_NORPC="true"
export ANYCABLE_NORPC
[ -n "${ANYCABLE_BROADCAST_ADAPTER:-}" ] || ANYCABLE_BROADCAST_ADAPTER="http"
export ANYCABLE_BROADCAST_ADAPTER
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add WEBSOCKET_URL "ws://<your ZimaOS IP>:8389/cable"
cred_add BROADCAST_URL "http://<your ZimaOS IP>:8389/_broadcast"
cred_add ANYCABLE_SECRET "$ANYCABLE_SECRET"
cred_note "Also saved in /DATA/AppData/anycable/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/health &

exec "$@"
