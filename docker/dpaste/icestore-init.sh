#!/bin/sh
# IceStore start script for dpaste. Runs once per start, as root.
#
#   #   - SECRET_KEY: the value from the app settings, else the one saved in #
#   /db/.icestore-secrets.env (made on the first start). #   - DATABASE_URL
#   blank means SQLite in /db/dpaste.sqlite.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/db/.icestore-secrets.env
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
keep SECRET_KEY 32
[ -n "${DATABASE_URL:-}" ] || DATABASE_URL="sqlite:////db/dpaste.sqlite"
export DATABASE_URL
[ -n "${PORT:-}" ] || PORT="8000"
export PORT
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
