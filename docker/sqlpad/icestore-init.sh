#!/bin/sh
# IceStore start script for SQLPad. Runs once per start, as root:
#
#   SQLPAD_ADMIN blank means admin@example.com.
#   SQLPAD_ADMIN_PASSWORD and SQLPAD_SECRET set in the app settings win; blank
#   means the ones in /var/lib/sqlpad/.icestore-secrets.env, made on the first
#   start. SQLPad only uses the admin password when it makes that user.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/var/lib/sqlpad/.icestore-secrets.env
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
keep SQLPAD_ADMIN_PASSWORD 12
keep SQLPAD_SECRET 32
[ -n "${SQLPAD_ADMIN:-}" ] || SQLPAD_ADMIN=admin@example.com
export SQLPAD_ADMIN
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8338"
cred_add EMAIL "$SQLPAD_ADMIN"
cred_add PASSWORD "$SQLPAD_ADMIN_PASSWORD"
cred_note "Also saved in /DATA/AppData/sqlpad/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/api/app &

exec "$@"
