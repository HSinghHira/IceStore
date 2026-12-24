#!/bin/sh
# IceStore start script for NutriTrace. Runs on every start:
#   - JWT_SECRET set in the app settings: used as is.
#   - blank: the one in /data/db/.jwt_secret is used, made on the first
#     start (48 random bytes, base64). Keep it, or everyone is signed out.
#   - INSECURE_COOKIES blank: 1, so sign-in works on http://<ZimaOS IP>.
# Then upstream's own entrypoint runs.
set -eu
log() { echo "[icestore] $*"; }

mkdir -p /data/db /data/uploads
KEY=/data/db/.jwt_secret
if [ -z "${JWT_SECRET:-}" ]; then
  if [ ! -s "$KEY" ]; then
    umask 077
    head -c 48 /dev/urandom | base64 | tr -d '\n' > "$KEY.tmp"
    mv "$KEY.tmp" "$KEY"
    umask 022
    log "first start: made this install's JWT secret (/data/db/.jwt_secret)"
  fi
  JWT_SECRET=$(cat "$KEY")
fi
export JWT_SECRET
[ -n "${INSECURE_COOKIES:-}" ] || INSECURE_COOKIES=1
export INSECURE_COOKIES

# ZimaOS passes settings someone left empty as empty strings; drop them.
for v in PUBLIC_URL BASE_URL LOG_LEVEL USDA_API_KEY MEALIE_URL MEALIE_API_KEY AI_PROVIDER \
         OIDC_ISSUER OIDC_CLIENT_ID OIDC_CLIENT_SECRET SMTP_HOST SMTP_PORT SMTP_SECURE \
         SMTP_USER SMTP_PASS SMTP_FROM RECOVERY_TOKEN MAX_SESSION_HOURS MCP_ENABLED; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

exec /usr/local/bin/docker-entrypoint.sh "$@"
