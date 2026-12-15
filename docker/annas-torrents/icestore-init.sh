#!/bin/sh
# IceStore start script for the Anna's Torrents web UI. Upstream keeps its
# private API (everything but the public /view page) shut until API_TOKEN is
# set. This script makes one per install, keeps it in the data folder and
# shows it in the CREDENTIALS box, then runs upstream's entrypoint (which
# fixes ownership of /data and drops to the app user).
#
#   - API_TOKEN set (from the app settings): used, and written to the file.
#   - Blank or missing: the token in /data/.api_token, or a new random one
#     on first start.
set -eu

DATA=${DATA_DIR:-/data}
TOKEN_FILE=$DATA/.api_token
log() { echo "[icestore] $*"; }

mkdir -p "$DATA"
umask 077

if [ -n "${API_TOKEN:-}" ]; then
  if [ -s "$TOKEN_FILE" ] && [ "$(cat "$TOKEN_FILE")" != "$API_TOKEN" ]; then
    log "API_TOKEN from the app settings differs from the saved one; using API_TOKEN."
  fi
  printf '%s' "$API_TOKEN" > "$TOKEN_FILE.tmp"
  mv "$TOKEN_FILE.tmp" "$TOKEN_FILE"
elif [ ! -s "$TOKEN_FILE" ]; then
  head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$TOKEN_FILE.tmp"
  mv "$TOKEN_FILE.tmp" "$TOKEN_FILE"
  log "first start: made this install's API token (.api_token in the data folder)."
fi
API_TOKEN=$(cat "$TOKEN_FILE")
export API_TOKEN
# Back to normal permissions, so downloaded files are readable by others.
umask 022

# CREDENTIALS banner (docker/_common).
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7265"
cred_add "API TOKEN" "$API_TOKEN"
cred_note "Paste it in the web page under Settings. Also saved in /DATA/AppData/annas-torrents/data/.api_token."

/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/api/healthz" &

exec /entrypoint.sh "$@"
