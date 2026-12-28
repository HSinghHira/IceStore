#!/bin/bash
# IceStore start script for SportTracker. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and SECRET_KEY (signs
#     sessions), made on the first start.
#   - settings.json is written on every start; uploaded GPX files live in
#     /data/files.
#   - SportTracker prints the admin password once; run.sh saves it to
#     /data/admin-password.txt.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the sporttracker database and role.
#
# Then supervisord runs PostgreSQL and SportTracker (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://sporttracker:${DB_PASSWORD}@127.0.0.1:5432/sporttracker"
export DB_PASSWORD DATABASE_URL

ensure_secret SECRET_KEY 32
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY)
mkdir -p "$DATA/files"
[ -e "$DATA/admin-password.txt" ] || install -m 600 -o sporttracker /dev/null "$DATA/admin-password.txt"
chown -R sporttracker:sporttracker "$DATA/files"
cat > /opt/SportTracker/settings.json <<JSON
{
  "server": {"listen": "0.0.0.0", "port": 10022, "secret": "${SECRET_KEY}", "useSSL": false, "keyfile": "", "certfile": ""},
  "logging": {"enableRotatingLogFile": false, "fileName": "SportTracker.log", "maxBytes": 2097152, "numberOfBackups": 3},
  "database": {"uri": "postgresql://sporttracker:${DB_PASSWORD}@127.0.0.1:5432/sporttracker"},
  "gpxPreviewImages": {"enabled": ${GPX_PREVIEW_ENABLED:-false}, "url": "${GPX_PREVIEW_URL:-http://localhost:3000}", "timeout": 30, "width": 800, "height": 450, "dpi": 100, "lineWidth": 3, "lineColor": "#1267FF", "padding": 0.1, "basemap": "osm", "format": "jpeg", "quality": 85, "userAgent": "SportTracker"},
  "tileHunting": {"baseZoomLevel": 14, "borderColor": "#000000C8", "maxSquareColor": "#033E7DBF", "maxClusterColor": "#BD6533BF", "mapMinZoomLevel": 9, "warmCachesOnStartup": ${TILE_HUNTING_WARM_CACHES:-true}}
}
JSON
chown sporttracker /opt/SportTracker/settings.json

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE sporttracker LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE sporttracker OWNER sporttracker;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8474"
cred_add USER admin
cred_note "The admin password is in /DATA/AppData/sporttracker/data/admin-password.txt (open it with the Files app)."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
