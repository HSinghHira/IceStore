#!/bin/bash
# IceStore start script for Fuiz. Runs as root on every start:
#
#   - Fuiz's web pages carry absolute addresses for the game server, the
#     image server and the join link (PUBLIC_* settings). Upstream sets them
#     all from one domain. Here they come from PUBLIC_URL; while PUBLIC_URL
#     is empty or still has [ZIMAOS-IP-ADDRESS], they use a placeholder host
#     that nginx swaps for the address the browser used, so Fuiz works at
#     http://<ZimaOS IP>:7598 (or any other address) with nothing to set.
#   - The website builds its own URL from the Host and X-Forwarded-Proto
#     headers nginx passes (SvelteKit's HOST_HEADER/PROTOCOL_HEADER), so form
#     posts pass its origin check from any address.
#   - Every other blank variable is dropped, so Fuiz uses its default.
#
# Then supervisord runs the website, the game server, the image server and
# nginx (svc.sh).
set -euo pipefail

DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# The placeholder host: the website's own server-side requests to it go to
# nginx through /etc/hosts.
MARK=fuiz-origin.icestore.internal
mkdir -p "$DATA/web/storage" "$DATA/corkboard" /run/nginx

PUBLIC_URL=${PUBLIC_URL:-}
case $PUBLIC_URL in
  ""|*"[ZIMAOS-IP-ADDRESS]"*) BASE="http://$MARK"; DISPLAY_HOST=$MARK ;;
  *) BASE=${PUBLIC_URL%/}; DISPLAY_HOST=${BASE#*://} ;;
esac
case $BASE in
  https://*) WS_BASE="wss://${BASE#https://}" ;;
  *) WS_BASE="ws://${BASE#http://}" ;;
esac
grep -q " $MARK\$" /etc/hosts 2>/dev/null || echo "127.0.0.1 $MARK" >> /etc/hosts || log "could not add $MARK to /etc/hosts"

export PUBLIC_PLAY_URL=${PUBLIC_PLAY_URL:-$BASE}
export PUBLIC_DISPLAY_PLAY_URL=${PUBLIC_DISPLAY_PLAY_URL:-$DISPLAY_HOST}
export PUBLIC_BACKEND_URL=${PUBLIC_BACKEND_URL:-$BASE/api}
export PUBLIC_WS_URL=${PUBLIC_WS_URL:-$WS_BASE/api}
export PUBLIC_CORKBOARD_URL=${PUBLIC_CORKBOARD_URL:-$BASE/corkboard}
export FUIZ_ALLOWED_ORIGINS=${FUIZ_ALLOWED_ORIGINS:-}
export CORKBOARD_ALLOWED_ORIGINS=${CORKBOARD_ALLOWED_ORIGINS:-}
export DATABASE_URL=$DATA/web/fuiz.db STORAGE_PATH=$DATA/web/storage KV_DATABASE_URL=$DATA/web/kv.db
export HOST_HEADER=host PROTOCOL_HEADER=x-forwarded-proto
SHOWN_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7598}
# PUBLIC_* settings reach the browser, so drop the one Fuiz itself does not read
unset ORIGIN PUBLIC_URL

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

sed "s|@ORIGIN_HOST@|$MARK|g" /etc/nginx/icestore.conf.tpl > /etc/nginx/icestore.conf

cred_reset
cred_add URL "$(cred_url "$SHOWN_URL")"
cred_note "Fuiz needs no account: make a fuiz, press Start, and players join with the code."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
