#!/bin/sh
# IceStore start script for Hatsu. Runs once per start, as root.
#
#   HATSU_ACCESS_TOKEN set in the app settings wins; blank means the one in
#   /data/.icestore-secrets.env, made on the first start. HATSU_DATABASE_URL
#   blank means the SQLite file in /data. HATSU_PRIMARY_ACCOUNT blank means
#   HATSU_DOMAIN's site. A value that still has a placeholder stops with a
#   message.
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
keep HATSU_ACCESS_TOKEN 24
[ -n "${HATSU_LISTEN_HOST:-}" ] || HATSU_LISTEN_HOST="0.0.0.0"
export HATSU_LISTEN_HOST
[ -n "${HATSU_LISTEN_PORT:-}" ] || HATSU_LISTEN_PORT="3939"
export HATSU_LISTEN_PORT
[ -n "${HATSU_DATABASE_URL:-}" ] || HATSU_DATABASE_URL="sqlite:///data/hatsu.sqlite3?mode=rwc"
export HATSU_DATABASE_URL
case "${HATSU_DOMAIN:-}${HATSU_PRIMARY_ACCOUNT:-}" in
  *"["*"]"*)
    log "HATSU_DOMAIN and HATSU_PRIMARY_ACCOUNT still have a placeholder. Set them in the app settings (see the app's tips), then restart the app."
    sleep 300
    exit 1 ;;
esac
cd /app
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add ADMIN_API "https://$HATSU_DOMAIN/api/v0/admin"
cred_add HATSU_ACCESS_TOKEN "$HATSU_ACCESS_TOKEN"
cred_note "Also saved in /DATA/AppData/hatsu/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3939/ &

exec "$@"
