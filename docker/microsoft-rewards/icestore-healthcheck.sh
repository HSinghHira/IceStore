#!/bin/sh
# IceStore healthcheck for Microsoft-Rewards-Script: upstream's own check
# (cron and the Control API), given the token the start script made, then
# the IceStore dashboard on 8080. docker exec doesn't run the start script,
# so the token is read from its file here.
set -eu

APP=/usr/src/microsoft-rewards-script
TOKEN_FILE=$APP/config/.icestore-api-token

API_MODE=true
[ -n "${API_PORT:-}" ] || API_PORT=3010
if [ -z "${API_TOKEN:-}" ] && [ -s "$TOKEN_FILE" ]; then
  API_TOKEN=$(cat "$TOKEN_FILE")
fi
export API_MODE API_PORT API_TOKEN

cd "$APP"
scripts/docker/healthcheck.sh
node -e "fetch('http://127.0.0.1:8080/healthz',{signal:AbortSignal.timeout(3000)}).then(r=>process.exit(r.ok?0:1),()=>process.exit(1))"
