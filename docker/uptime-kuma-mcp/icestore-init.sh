#!/bin/sh
# IceStore start script for mcp-uptime-kuma. Runs as root (as upstream does),
# then hands over to upstream's entrypoint with -t streamable-http.
#
#   - /data/secrets.env: MCP_AUTH_TOKEN, made on first start. A token set in
#     the app settings wins.
#   - Every blank variable is dropped, so the default is used (ZimaOS passes
#     settings left empty as empty strings).
set -eu

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do unset "$v"; done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret MCP_AUTH_TOKEN 32
TOKEN_SET=
if [ -n "${MCP_AUTH_TOKEN:-}" ]; then TOKEN_SET=1; else MCP_AUTH_TOKEN=$(secret MCP_AUTH_TOKEN); fi
export MCP_AUTH_TOKEN
[ -n "$MCP_AUTH_TOKEN" ] || { log "could not make MCP_AUTH_TOKEN"; exit 1; }

if [ -z "${UPTIME_KUMA_URL:-}" ] || [ "${UPTIME_KUMA_URL#*ZIMAOS-IP-ADDRESS}" != "$UPTIME_KUMA_URL" ]; then
  log "UPTIME_KUMA_URL is not set: put your Uptime Kuma address (like http://192.168.1.20:3001) in the app settings."
fi

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: token_len=${#MCP_AUTH_TOKEN} url=${UPTIME_KUMA_URL:-unset} args=$*"
  exit 0
fi

cd /app
cred_reset
cred_add MCP_URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7187/mcp")"
if [ -n "$TOKEN_SET" ]; then
  cred_add TOKEN "(the one you set in MCP_AUTH_TOKEN)"
else
  cred_add TOKEN "$MCP_AUTH_TOKEN"
fi
cred_note "Clients send it as the header  Authorization: Bearer <token>"
cred_note "Saved in /DATA/AppData/uptime-kuma-mcp/data/secrets.env"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-3000}/health" &

exec ./docker-entrypoint.sh "$@"
