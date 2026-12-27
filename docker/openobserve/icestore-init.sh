#!/bin/sh
# IceStore start script for OpenObserve. Runs once per start, as root:
#
#   ZO_ROOT_USER_PASSWORD set in the app settings wins; blank means the one
#   in /data/.icestore-secrets.env, made on the first start.
#   ZO_ROOT_USER_EMAIL blank means root@example.com. OpenObserve only uses
#   both when it makes the first user.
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
keep ZO_ROOT_USER_PASSWORD 12
[ -n "${ZO_ROOT_USER_EMAIL:-}" ] || ZO_ROOT_USER_EMAIL=root@example.com
[ -n "${ZO_DATA_DIR:-}" ] || ZO_DATA_DIR=/data
export ZO_ROOT_USER_EMAIL ZO_DATA_DIR
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8342"
cred_add EMAIL "$ZO_ROOT_USER_EMAIL"
cred_add PASSWORD "$ZO_ROOT_USER_PASSWORD"
cred_note "Only used for the first user. Change it in the app after you sign in."
cred_note "Also saved in /DATA/AppData/openobserve/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:5080/healthz &

exec "$@"
