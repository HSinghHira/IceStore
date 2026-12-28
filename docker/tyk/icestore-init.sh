#!/bin/sh
# IceStore start script for Tyk Gateway. Runs once per start, as root.
#
#   TYK_GW_SECRET comes from the app settings, else from
#   /data/.icestore-secrets.env (made on the first start); send it as the
#   x-tyk-authorization header to the /tyk management API. API definitions
#   live in /data/apps and policies in /data/policies. Redis is the tyk-redis
#   container (TYK_GW_STORAGE_HOST).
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
keep TYK_GW_SECRET 24
[ -n "${TYK_GW_STORAGE_HOST:-}" ] || TYK_GW_STORAGE_HOST="tyk-redis"
export TYK_GW_STORAGE_HOST
[ -n "${TYK_GW_STORAGE_PORT:-}" ] || TYK_GW_STORAGE_PORT="6379"
export TYK_GW_STORAGE_PORT
[ -n "${TYK_GW_APPPATH:-}" ] || TYK_GW_APPPATH="/data/apps"
export TYK_GW_APPPATH
[ -n "${TYK_GW_POLICIES_POLICYSOURCE:-}" ] || TYK_GW_POLICIES_POLICYSOURCE="file"
export TYK_GW_POLICIES_POLICYSOURCE
[ -n "${TYK_GW_POLICIES_POLICYPATH:-}" ] || TYK_GW_POLICIES_POLICYPATH="/data/policies"
export TYK_GW_POLICIES_POLICYPATH
mkdir -p /data/apps /data/policies
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8463/hello"
cred_note "Also saved in /DATA/AppData/tyk/data/.icestore-secrets.env (TYK_GW_SECRET)"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/hello &

exec "$@"
