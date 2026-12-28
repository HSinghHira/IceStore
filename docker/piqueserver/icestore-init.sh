#!/bin/sh
# IceStore start script for piqueserver. Runs once per start, as root.
#
#   Files already in /data/config are never touched, so your own changes stay.
#   ADMIN_PASSWORD set in the app settings wins; blank means the one in
#   /data/.icestore-secrets.env, made on the first start.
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
keep ADMIN_PASSWORD 9
if [ ! -d /data/config ]; then
  cp -r /app/config /data/config
  log "first start: copied the default config, maps and scripts to /data/config"
fi
# Game port 8413 inside too, so the aos:// address the server shows is right,
# and an admin password of its own for /login.
set -- /app/venv/bin/piqueserver -d /data/config -j "{\"port\": 8413, \"passwords\": {\"admin\": [\"$ADMIN_PASSWORD\"]}}"
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add GAME_PORT "8413/udp"
cred_add ADMIN_PASSWORD "$ADMIN_PASSWORD"
cred_note "Also saved in /DATA/AppData/piqueserver/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:32886/ &

exec "$@"
