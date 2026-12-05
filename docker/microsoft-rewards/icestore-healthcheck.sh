#!/bin/sh
# IceStore healthcheck for Microsoft-Rewards-Script: upstream's own check,
# given the API token the start script made (docker exec doesn't run the
# start script, so the token is read from its file here). A blank setting
# counts as unset, the same as in the start script.
set -eu

APP=/usr/src/microsoft-rewards-script
TOKEN_FILE=$APP/config/.icestore-api-token

[ -n "${API_MODE:-}" ] || unset API_MODE
[ -n "${API_PORT:-}" ] || unset API_PORT
if [ -z "${API_TOKEN:-}" ] && [ -s "$TOKEN_FILE" ]; then
  API_TOKEN=$(cat "$TOKEN_FILE")
  export API_TOKEN
fi
[ -n "${API_TOKEN:-}" ] || unset API_TOKEN

cd "$APP"
exec scripts/docker/healthcheck.sh
