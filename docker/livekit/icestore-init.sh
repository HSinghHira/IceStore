#!/bin/sh
# IceStore start script for LiveKit Server. Runs once per start, as root.
#
#   LIVEKIT_API_SECRET set in the app settings wins; blank means the one in
#   /data/.icestore-secrets.env, made on the first start. LIVEKIT_API_KEY
#   blank means icestore. LIVEKIT_KEYS is made from the two unless it is set.
#   A NODE_IP that still has the placeholder is dropped, so LiveKit finds an
#   address itself.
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
keep LIVEKIT_API_SECRET 24
[ -n "${LIVEKIT_API_KEY:-}" ] || LIVEKIT_API_KEY="icestore"
export LIVEKIT_API_KEY
[ -n "${UDP_PORT:-}" ] || UDP_PORT="8386"
export UDP_PORT
[ -n "${LIVEKIT_KEYS:-}" ] || LIVEKIT_KEYS="$LIVEKIT_API_KEY: $LIVEKIT_API_SECRET"
export LIVEKIT_KEYS
[ -n "${LIVEKIT_CONFIG:-}" ] || LIVEKIT_CONFIG="port: 7880
rtc:
  tcp_port: 8385"
export LIVEKIT_CONFIG
case "${NODE_IP:-}" in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "NODE_IP still has the placeholder: set it to your ZimaOS IP in the app settings. Until then LiveKit guesses its address, and calls from other devices may not connect."
    unset NODE_IP ;;
esac
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "ws://<your ZimaOS IP>:8384"
cred_add API_KEY "$LIVEKIT_API_KEY"
cred_add API_SECRET "$LIVEKIT_API_SECRET"
cred_note "Also saved in /DATA/AppData/livekit/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:7880/ &

exec "$@"
