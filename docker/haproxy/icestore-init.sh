#!/bin/sh
# IceStore start script for HAProxy. Runs once per start, as root.
#
#   A haproxy.cfg already in /data is never touched, so your own changes stay.
#   STATS_PASSWORD set in the app settings wins; blank means the one in
#   /data/.icestore-secrets.env, made on the first start. BACKEND_ADDRESS
#   blank (or still the placeholder) means the statistics page itself.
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
keep STATS_PASSWORD 9
if [ -z "${BACKEND_ADDRESS:-}" ] || [ "${BACKEND_ADDRESS#*[}" != "$BACKEND_ADDRESS" ]; then
  BACKEND_ADDRESS="127.0.0.1:8404"
fi
export BACKEND_ADDRESS
mkdir -p /data
if [ ! -s /data/haproxy.cfg ]; then
  cp /usr/local/share/icestore/haproxy.cfg /data/haproxy.cfg
  log "first start: wrote a starter /data/haproxy.cfg (edit it in the Files app, then restart the app)"
fi
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add STATS_URL "http://<your ZimaOS IP>:8398"
cred_add USERNAME "admin"
cred_add PASSWORD "$STATS_PASSWORD"
cred_note "Also saved in /DATA/AppData/haproxy/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh  &

exec "$@"
