#!/bin/sh
# IceStore start script for bloglite. Runs once per start, as root.
#
#   BLOGLITE_PASSWORD set in the app settings wins; blank means the one in
#   /data/.icestore-secrets.env, made on the first start. BLOGLITE_USERNAME
#   blank means admin. A BLOGLITE_DOMAIN that still has the placeholder
#   becomes localhost, and the log says what to do.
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
keep BLOGLITE_PASSWORD 9
[ -n "${BLOGLITE_USERNAME:-}" ] || BLOGLITE_USERNAME="admin"
export BLOGLITE_USERNAME
[ -n "${BLOGLITE_DATABASE_PATH:-}" ] || BLOGLITE_DATABASE_PATH="/data/db.sqlite"
export BLOGLITE_DATABASE_PATH
case "${BLOGLITE_DOMAIN:-}" in
  ""|*"["*"]"*)
    log "BLOGLITE_DOMAIN still has the placeholder: set it to your blog's domain (or your ZimaOS IP) in the app settings. Using localhost until then."
    BLOGLITE_DOMAIN=localhost ;;
esac
export BLOGLITE_DOMAIN
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8429"
cred_add USERNAME "$BLOGLITE_USERNAME"
cred_add PASSWORD "$BLOGLITE_PASSWORD"
cred_note "Also saved in /DATA/AppData/bloglite/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh  &

exec "$@"
