#!/bin/sh
# IceStore start script for rqbit. Runs once per start, as root:
#
#   RQBIT_HTTP_BASIC_AUTH_USERPASS set in the app settings (user:password)
#   wins; blank means zima and the password in
#   /home/rqbit/db/.icestore-secrets.env, made on the first start.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/home/rqbit/db/.icestore-secrets.env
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
if [ -z "${RQBIT_HTTP_BASIC_AUTH_USERPASS:-}" ]; then
  keep WEB_PASSWORD 12
  RQBIT_HTTP_BASIC_AUTH_USERPASS="zima:$WEB_PASSWORD"
  unset WEB_PASSWORD
fi
export RQBIT_HTTP_BASIC_AUTH_USERPASS
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8343/web/"
cred_add USERNAME "${RQBIT_HTTP_BASIC_AUTH_USERPASS%%:*}"
cred_add PASSWORD "${RQBIT_HTTP_BASIC_AUTH_USERPASS#*:}"
cred_note "Also saved in /DATA/AppData/rqbit/db/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh &

exec "$@"
