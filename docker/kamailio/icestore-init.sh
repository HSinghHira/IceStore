#!/bin/sh
# IceStore start script for Kamailio. Runs once per start, as root.
#
#   Files already in the data folder are never touched, so your changes stay.
#   SIP_PORT blank means 8422; change the published ports to match.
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
if [ ! -s /data/kamailio.cfg ]; then
  cp -a /usr/local/share/icestore/kamailio/. /data/
  log "first start: copied the default kamailio.cfg to the data folder (edit it in the Files app, then restart the app)"
fi
[ -n "${SIP_PORT:-}" ] || SIP_PORT=8422
set -- kamailio -DD -E -f /data/kamailio.cfg -m "${SHM_MEMORY:-64}" -M "${PKG_MEMORY:-8}" -l "udp:0.0.0.0:$SIP_PORT" -l "tcp:0.0.0.0:$SIP_PORT"
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
