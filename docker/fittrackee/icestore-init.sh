#!/bin/bash
# IceStore start script for FitTrackee. Runs as root, once per start:
#
#   - /data/secrets.env: APP_SECRET_KEY and the database password, made on
#     first start.
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. The first account (user name admin, role owner) is made
#     once, after the first database upgrade (svc.sh).
#   - first start: initdb, the fittrackee database and role, and PostGIS.
#
# Then supervisord runs PostgreSQL and FitTrackee (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/uploads" "$DATA/staticmap_cache" "$DATA/logs"
umask 077
touch "$SECRETS"
ensure_secret APP_SECRET_KEY 32
ensure_secret DB_PASS 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASS=$(secret DB_PASS)
APP_SECRET_KEY=$(secret APP_SECRET_KEY)
export APP_SECRET_KEY DB_PASS
export DATABASE_URL="postgresql://fittrackee:${DB_PASS}@127.0.0.1:5432/fittrackee"

# ---- first admin ----
[ -n "${ADMIN_EMAIL:-}" ] || ADMIN_EMAIL=admin@example.com
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export ADMIN_EMAIL ADMIN_PASSWORD

# ---- your settings: blank means FitTrackee's default ----
for v in JWT_SECRET_KEY JWT_SESSION_DURATION APP_WORKERS APP_TIMEOUT LOG_LEVEL REDIS_URL \
         API_RATE_LIMITS EMAIL_URL SENDER_EMAIL TILE_SERVER_URL STATICMAP_SUBDOMAINS MAP_ATTRIBUTION \
         DEFAULT_STATICMAP STADIAMAPS_API_KEY THUNDERFOREST_API_KEY OPEN_ELEVATION_API_URL \
         VALHALLA_API_URL NOMINATIM_URL ENABLE_HEATMAP WEATHER_API_PROVIDER WEATHER_API_KEY; do
  [ -n "${!v:-}" ] || unset "$v"
done
# FitTrackee refuses to start without UI_URL (links in emails use it).
export UI_URL=${UI_URL:-http://localhost:7407}
# Secure cookies only work over https; most installs open on plain http.
case $UI_URL in https://*) d=true ;; *) d=false ;; esac
export JWT_COOKIE_SECURE=${JWT_COOKIE_SECURE:-$d}
umask 022

chown -R fittrackee:fittrackee "$DATA/uploads" "$DATA/staticmap_cache" "$DATA/logs"

# ---- PostgreSQL + PostGIS ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE fittrackee LOGIN PASSWORD '${DB_PASS}';" \
          -c "CREATE DATABASE fittrackee OWNER fittrackee;"
  pg_psql -d fittrackee -c "CREATE EXTENSION IF NOT EXISTS postgis;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7407"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/fittrackee/data/.admin_password"
cred_note "Only used for the first admin. Change it in your account settings after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
