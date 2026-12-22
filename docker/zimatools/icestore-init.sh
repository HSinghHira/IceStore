#!/bin/bash
# IceStore start script for ZimaTools. Makes this install's admin password
# and MCP token once (kept in /data), starts the dashboard (upstream's web
# image, on 8080) in the background, then runs upstream's MCP server.
#
#   - ZIMATOOLS_ADMIN_PASSWORD set: used. Blank: /data/admin-password.txt,
#     made on first start. It opens the dashboard and approves OAuth clients.
#   - ZIMATOOLS_MCP_TOKEN set: used. Blank: /data/.mcp_token, made on first
#     start. MCP clients on your network send it as a Bearer token.
#   - Every other setting left blank is dropped, so upstream's default is used.
set -euo pipefail

DATA=${ZIMATOOLS_DATA_DIR:-/data}
log() { echo "[icestore] $*"; }
save() { printf '%s' "$2" > "$1.tmp"; mv "$1.tmp" "$1"; }
random_hex() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

umask 077
mkdir -p "$DATA"
touch "$DATA/.icestore-write-test" 2>/dev/null || { log "cannot write to $DATA; check the app's data folder"; exit 1; }
rm -f "$DATA/.icestore-write-test"

# Blank settings from the app settings mean "use the default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

# keep_or_make VAR FILE BYTES: the setting when given, else the saved one,
# else a new random one (saved).
keep_or_make() {
  local var=$1 file=$2 bytes=$3 val=${!1:-}
  if [ -z "$val" ]; then
    if [ ! -s "$file" ]; then
      save "$file" "$(random_hex "$bytes")"
      log "first start: made $var ($(basename "$file") in the data folder)"
    fi
    val=$(cat "$file")
  fi
  printf -v "$var" '%s' "$val"
  export "${var?}"
}
keep_or_make ZIMATOOLS_ADMIN_PASSWORD "$DATA/admin-password.txt" 12
keep_or_make ZIMATOOLS_MCP_TOKEN "$DATA/.mcp_token" 24

# Upstream's compose values for the MCP server (both services share one
# network namespace here, as upstream's sidecar setup does).
export MCP_TRANSPORT=${MCP_TRANSPORT:-http} MCP_HOST=${MCP_HOST:-0.0.0.0} MCP_PORT=${MCP_PORT:-8765} \
       MCP_ENDPOINT=${MCP_ENDPOINT:-/mcp} MCP_CORS_ORIGIN=${MCP_CORS_ORIGIN:-*} \
       API_PORT=${API_PORT:-8766} API_CORS_ORIGIN=${API_CORS_ORIGIN:-*} \
       ZIMAOS_API_BASE=${ZIMAOS_API_BASE:-http://127.0.0.1} ZIMATOOLS_DATA_DIR="$DATA"

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:7334"
cred_add "ADMIN PASSWORD" "$ZIMATOOLS_ADMIN_PASSWORD"
cred_add "MCP URL" "http://<your ZimaOS IP>:7334/mcp"
cred_add "MCP TOKEN" "$ZIMATOOLS_MCP_TOKEN"
cred_note "Also saved in /DATA/AppData/zimatools/data (admin-password.txt, .mcp_token)"

# The dashboard: upstream's web image (serve-dist.mjs), restarted if it stops.
(
  cd /srv
  while :; do
    HOST=0.0.0.0 PORT=8080 API_UPSTREAM="http://127.0.0.1:$API_PORT" MCP_UPSTREAM="http://127.0.0.1:$MCP_PORT" \
      node serve-dist.mjs 2>&1 | sed -u 's/^/[web] /' || true
    log "the dashboard stopped; starting it again in 3 seconds"
    sleep 3
  done
) &

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/health &

exec "$@"
