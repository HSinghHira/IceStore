#!/bin/sh
# IceStore start script for Websurfx. Runs once per start, as root.
#
#   Files already in the config folder are never touched, so your own changes
#   stay.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/etc/xdg/websurfx/.icestore-secrets.env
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
for f in config.lua allowlist.txt blocklist.txt; do
  if [ ! -e "/etc/xdg/websurfx/$f" ]; then
    cp "/usr/local/share/icestore/$f" "/etc/xdg/websurfx/$f"
    log "first start: wrote /etc/xdg/websurfx/$f (edit it in the Files app, then restart the app)"
  fi
done
cd /
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
