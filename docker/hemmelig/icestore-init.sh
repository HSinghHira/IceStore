#!/bin/sh
# IceStore start script for Hemmelig. Runs once per start, as root:
#
#   BETTER_AUTH_SECRET set in the app settings wins; blank means the one in
#   /app/database/.icestore-secrets.env, made on the first start.
#   HEMMELIG_BASE_URL and BETTER_AUTH_URL blank mean http://localhost:8341.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/app/database/.icestore-secrets.env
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
keep BETTER_AUTH_SECRET 32
[ -n "${HEMMELIG_BASE_URL:-}" ] || HEMMELIG_BASE_URL=http://localhost:8341
[ -n "${BETTER_AUTH_URL:-}" ] || BETTER_AUTH_URL=$HEMMELIG_BASE_URL
export HEMMELIG_BASE_URL BETTER_AUTH_URL
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
exec "$@"
