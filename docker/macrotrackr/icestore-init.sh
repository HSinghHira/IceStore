#!/bin/sh
# IceStore start script for MacroTrackr. Runs as root on every start:
#
#   - the SQLite database lives in /data (DATABASE_PATH);
#   - self-hosted mode with local accounts, no billing and no analytics,
#     as upstream's own compose file sets;
#   - APP_URL and CORS_ORIGIN come from PUBLIC_URL when it is set (only
#     needed behind a reverse proxy with your own domain). While PUBLIC_URL
#     is http or unset, nginx drops the Secure flag from the session cookie
#     (the backend sets it in production), or browsers on plain http
#     couldn't stay signed in.
#   - every other variable is the backend's own; blank ones are dropped so
#     the backend uses its default.
set -eu

APP_PORT=7490
mkdir -p /data

: "${DATABASE_PATH:=/data/macrotrackr.db}"
: "${APP_MODE:=self-hosted}"
: "${AUTH_MODE:=local}"
: "${BILLING_MODE:=disabled}"
: "${ANALYTICS_MODE:=disabled}"
: "${TRUST_PROXY:=true}"
: "${HOST:=127.0.0.1}"
PUBLIC_URL=${PUBLIC_URL:-}
PUBLIC_URL=${PUBLIC_URL%/}
: "${APP_URL:=${PUBLIC_URL:-http://localhost:$APP_PORT}}"
: "${CORS_ORIGIN:=$APP_URL}"
export DATABASE_PATH APP_MODE AUTH_MODE BILLING_MODE ANALYTICS_MODE TRUST_PROXY HOST APP_URL CORS_ORIGIN

case $PUBLIC_URL in
  https://*) : > /etc/nginx/icestore-cookie.conf ;;
  *) echo 'proxy_cookie_flags ~ nosecure;' > /etc/nginx/icestore-cookie.conf ;;
esac

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do unset "$v"; done

echo "[icestore] MacroTrackr on port $APP_PORT; the first account you register is yours. Set ENABLE_SIGNUPS=0 afterwards to stop new sign-ups."
exec "$@"
