#!/bin/bash
# IceStore start script for Docmost MCP. Runs as root, once per start:
#
#   - /data/icestore-secrets.env: MCP_TOKEN (what AI clients send as
#     "Authorization: Bearer ...") and UI_PASSWORD (the settings page), made
#     on first start. MCP_TOKEN or UI_PASSWORD set in the app settings win.
#   - DOCMOST_*: read by upstream's start script only while
#     /data/config.json does not exist yet (the first start); after that the
#     settings page changes them. A DOCMOST_BASE_URL still holding
#     [ZIMAOS-IP-ADDRESS] is left out, so the page asks for it.
#   - Every other blank variable is dropped, so upstream's defaults apply.
#
# Then supervisord runs upstream's start script (on 8002) and nginx (8000).
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/icestore-secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret MCP_TOKEN 32
ensure_secret UI_PASSWORD 12
MCP_SET=; UI_SET=
if [ -n "${MCP_TOKEN:-}" ]; then MCP_SET=1; else MCP_TOKEN=$(secret MCP_TOKEN); fi
if [ -n "${UI_PASSWORD:-}" ]; then UI_SET=1; else UI_PASSWORD=$(secret UI_PASSWORD); fi
[ -n "${UI_USER:-}" ] || UI_USER=admin
case $MCP_TOKEN in
  *[!A-Za-z0-9._~+/=-]*) log "MCP_TOKEN may only use letters, digits and . _ ~ + / = -"; exit 1 ;;
esac

case ${DOCMOST_BASE_URL:-} in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "DOCMOST_BASE_URL still has [ZIMAOS-IP-ADDRESS]: enter your Docmost address on the settings page, or set it in the app settings."
    unset DOCMOST_BASE_URL ;;
esac
export PORT=8002

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: user=$UI_USER token_len=${#MCP_TOKEN} base=${DOCMOST_BASE_URL:-unset}"
  exit 0
fi

mkdir -p /run/icestore
(umask 027; printf '%s:%s\n' "$UI_USER" "$(openssl passwd -apr1 "$UI_PASSWORD")" > /run/icestore/htpasswd)
chown root:www-data /run/icestore/htpasswd
sed "s|@MCP_TOKEN@|$MCP_TOKEN|" /etc/nginx/icestore.conf.tpl > /etc/nginx/conf.d/docmost-mcp.conf
chmod 640 /etc/nginx/conf.d/docmost-mcp.conf

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7181"
cred_add USER "$UI_USER"
if [ -n "$UI_SET" ]; then cred_add PASSWORD "(the one you set in UI_PASSWORD)"; else cred_add PASSWORD "$UI_PASSWORD"; fi
if [ -n "$MCP_SET" ]; then cred_add MCP_TOKEN "(the one you set in MCP_TOKEN)"; else cred_add MCP_TOKEN "$MCP_TOKEN"; fi
cred_note "AI clients: URL http://<your ZimaOS IP>:7181/mcp with the header Authorization: Bearer <MCP_TOKEN>."
cred_note "Both are also in /DATA/AppData/docmost-mcp/data/icestore-secrets.env"
unset UI_PASSWORD

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
