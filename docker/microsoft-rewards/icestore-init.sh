#!/bin/sh
# IceStore start script for Microsoft-Rewards-Script (Debian, root).
#
#   - Settings left blank in ZimaOS are dropped, so upstream's defaults apply.
#   - API_MODE (true in the image): the Control API on API_PORT (3010).
#   - API_TOKEN set: used as is. Blank: the token in
#     config/.icestore-api-token, made on the first start and shown in the
#     CREDENTIALS banner. The healthcheck reads the same file.
#   - Then upstream's entrypoint runs (config.json, cron, first run).
set -eu

APP=/usr/src/microsoft-rewards-script
TOKEN_FILE=$APP/config/.icestore-api-token
PORT=7145
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$APP/config"

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset

if [ "${API_MODE:-false}" = "true" ]; then
  if [ -n "${API_TOKEN:-}" ]; then
    TOKEN_SHOWN="(the one you set in API_TOKEN)"
  else
    if [ ! -s "$TOKEN_FILE" ]; then
      (
        umask 077
        head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$TOKEN_FILE.tmp"
      )
      mv "$TOKEN_FILE.tmp" "$TOKEN_FILE"
      log "first start: made the Control API token (config/.icestore-api-token)."
    fi
    API_TOKEN=$(cat "$TOKEN_FILE")
    [ -n "$API_TOKEN" ] || { log "could not make the Control API token"; exit 1; }
    TOKEN_SHOWN=$API_TOKEN
  fi
  export API_TOKEN
  cred_add "CONTROL API" "http://<your ZimaOS IP>:$PORT"
  cred_add "API TOKEN" "$TOKEN_SHOWN"
  cred_note "Send it as the header  Authorization: Bearer <token>"
else
  cred_note "The Control API is off (API_MODE is not true). See the logs for each run."
fi
if [ -z "${ACCOUNT_1_EMAIL:-}" ] || [ "${ACCOUNT_1_EMAIL:-}" = "CHANGEME" ]; then
  cred_note "Set ACCOUNT_1_EMAIL to your Microsoft email in the app settings."
fi
/usr/local/lib/icestore/credentials.sh &

exec /usr/local/bin/entrypoint.sh "$@"
