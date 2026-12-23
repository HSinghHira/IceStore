#!/bin/sh
# IceStore start script for Nightlio. Runs as root, once per start:
#
#   - /app/data/icestore-secrets.env: SECRET_KEY and JWT_SECRET, made on the
#     first start (upstream falls back to a known dev key). A value set in
#     the app settings wins.
#   - blank settings are dropped, so Nightlio uses its defaults.
#
# Then supervisord runs the API (gunicorn on localhost) and nginx on 8080.
set -eu

DATA=/app/data
SECRETS=$DATA/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
ensure_secret SECRET_KEY 32
ensure_secret JWT_SECRET 32
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY)
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
[ -n "$SECRET_KEY" ] && [ -n "$JWT_SECRET" ] || { log "could not make the secrets"; exit 1; }
export SECRET_KEY JWT_SECRET
[ -z "${NEW_SECRET_KEY:-}" ] || log "made this install's secrets in $SECRETS"

for v in ENABLE_GOOGLE_OAUTH GOOGLE_CLIENT_ID GOOGLE_CLIENT_SECRET GOOGLE_CALLBACK_URL DEFAULT_SELF_HOST_ID CORS_ORIGINS; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
