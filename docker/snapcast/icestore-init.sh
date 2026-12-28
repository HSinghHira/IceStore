#!/bin/sh
# IceStore start script for Snapcast. Runs once per start, as root.
#
#   SNAPSERVER_SOURCE set in the app settings replaces the default source, a
#   pipe at /data/snapfifo.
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
mkdir -p /data
[ -n "${SNAPSERVER_SOURCE:-}" ] || SNAPSERVER_SOURCE="pipe:///data/snapfifo?name=Default&mode=create"
# Settings are written fresh on every start; change them in the app settings.
cat > /tmp/snapserver.conf <<EOF
[server]
datadir = /data
[http]
enabled = true
bind_to_address = 0.0.0.0
port = 1780
doc_root = /usr/share/snapserver/snapweb
[tcp]
enabled = true
bind_to_address = 0.0.0.0
port = 1705
[stream]
bind_to_address = 0.0.0.0
port = 1704
source = $SNAPSERVER_SOURCE
[logging]
filter = *:info
EOF
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

exec "$@"
