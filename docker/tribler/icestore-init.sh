#!/bin/sh
# IceStore start script for Tribler.
#
#   - CORE_API_KEY set (from the app settings): used, and written to the file.
#   - Blank or missing: the key in /state/.api_key, or a new random one on
#     first start. Tribler's web page and API refuse requests without it.
#
# Tribler's API (and the web page under /ui) only listens on 127.0.0.1, so
# socat forwards 0.0.0.0:8080 to it. Everything runs as root, so the two
# bind folders ZimaOS makes (owned by root) are writable.
set -eu

STATE=${TSTATEDIR:-/state}
KEY_FILE=$STATE/.api_key
API_PORT=${CORE_API_PORT:-8085}
log() { echo "[icestore] $*"; }

mkdir -p "$STATE" "$HOME/Downloads"
umask 077

if [ -n "${CORE_API_KEY:-}" ]; then
  printf '%s' "$CORE_API_KEY" > "$KEY_FILE.tmp"
  mv "$KEY_FILE.tmp" "$KEY_FILE"
elif [ ! -s "$KEY_FILE" ]; then
  head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$KEY_FILE.tmp"
  mv "$KEY_FILE.tmp" "$KEY_FILE"
  log "first start: made this install's API key (.api_key in the state folder)."
fi
CORE_API_KEY=$(cat "$KEY_FILE")
export CORE_API_KEY CORE_API_PORT="$API_PORT"
umask 022

# The web page for other devices.
socat TCP-LISTEN:8080,fork,reuseaddr "TCP:127.0.0.1:$API_PORT" &

# CREDENTIALS banner (docker/_common).
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7268/ui/#/downloads/all?key=$CORE_API_KEY"
cred_add "API KEY" "$CORE_API_KEY"
cred_note "Open the URL above once; the web page keeps the key after that."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:$API_PORT/ui/" &

exec "$@"
