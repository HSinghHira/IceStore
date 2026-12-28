#!/bin/sh
# IceStore start script for IronClaw. Runs once per start, as root.
#
#   IRONCLAW_REBORN_WEBUI_TOKEN comes from the app settings, else from
#   /data/.icestore-secrets.env (made on the first start). You paste it into
#   the web chat to sign in.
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
keep IRONCLAW_REBORN_WEBUI_TOKEN 32
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

cred_reset
cred_add URL "http://<your ZimaOS IP>:8478"
cred_add TOKEN "${IRONCLAW_REBORN_WEBUI_TOKEN}"
cred_note "Also saved in /DATA/AppData/ironclaw/data/.icestore-secrets.env (IRONCLAW_REBORN_WEBUI_TOKEN)"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

exec "$@"
