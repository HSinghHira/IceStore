#!/bin/sh
# IceStore start script for OpenSIPS. Runs once per start, as root.
#
#   Files already in the data folder are never touched, so your changes stay.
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
if [ ! -s /data/opensips.cfg ]; then
  cp -a /usr/local/share/icestore/opensips/. /data/
  # Upstream's sample listens on 127.0.0.1 only; listen on every address,
  # on the app's SIP port.
  sed -i 's|^socket=udp:127.0.0.1:5060.*|socket=udp:0.0.0.0:8423|' /data/opensips.cfg
  log "first start: copied the default opensips.cfg to the data folder (edit it in the Files app, then restart the app)"
fi
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
