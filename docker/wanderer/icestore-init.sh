#!/bin/bash
# IceStore start script for wanderer. Runs as root, once per start:
#
#   - /data/secrets.env: the Meilisearch master key, the PocketBase
#     encryption key (exactly 32 characters) and the secret the web app
#     uses to talk to PocketBase, made on first start.
#   - ORIGIN: the address you open wanderer at. wanderer needs it to be
#     right; with the [ZIMAOS-IP-ADDRESS] placeholder left in, it falls
#     back to localhost and wanderer shows a warning until it is set.
#
# Then supervisord runs Meilisearch, PocketBase and the web app (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/meili" "$DATA/pb_data" "$DATA/plugins" "$DATA/uploads"
umask 077
touch "$SECRETS"
ensure_secret MEILI_KEY 24
ensure_secret PB_KEY 16
ensure_secret PROXY_SECRET 24
MEILI_MASTER_KEY=$(secret MEILI_KEY)
POCKETBASE_ENCRYPTION_KEY=$(secret PB_KEY)
POCKETBASE_PROXY_SECRET=$(secret PROXY_SECRET)
export MEILI_MASTER_KEY POCKETBASE_ENCRYPTION_KEY POCKETBASE_PROXY_SECRET
umask 022

ORIGIN=${ORIGIN:-http://localhost:7422}
case $ORIGIN in
  *'[ZIMAOS-IP-ADDRESS]'*)
    log "ORIGIN still says [ZIMAOS-IP-ADDRESS]; using http://localhost:7422 until you set your ZimaOS IP address."
    ORIGIN=http://localhost:7422 ;;
esac
export ORIGIN=${ORIGIN%/}

# ---- your settings: blank means wanderer's default ----
for v in PUBLIC_DISABLE_SIGNUP PUBLIC_PRIVATE_INSTANCE PUBLIC_VALHALLA_URL VALHALLA_URL \
         PUBLIC_NOMINATIM_URL PUBLIC_OVERPASS_API_URL BODY_SIZE_LIMIT UPLOAD_USER UPLOAD_PASSWORD; do
  [ -n "${!v:-}" ] || unset "$v"
done
export PUBLIC_DISABLE_SIGNUP=${PUBLIC_DISABLE_SIGNUP:-false}
export BODY_SIZE_LIMIT=${BODY_SIZE_LIMIT:-2G}
export VALHALLA_URL=${VALHALLA_URL:-${PUBLIC_VALHALLA_URL:-https://valhalla1.openstreetmap.de}}

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
