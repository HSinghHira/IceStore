#!/bin/sh
# IceStore start script for OpenHands Agent Canvas. Runs once per start, as root.
#
#   Nothing else changes; upstream makes its own session key in the state
#   folder.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/home/openhands/.openhands/.icestore-secrets.env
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
# ZimaOS makes the data folders owned by root; the app runs as openhands
# (uid 10001) and must be able to write them.
mkdir -p /home/openhands/.openhands /projects
chown 10001:10001 /home/openhands/.openhands /projects
chown 10001:10001 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
set -- setpriv --reuid=10001 --regid=10001 --init-groups env HOME=/home/openhands "$@"
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
