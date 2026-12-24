#!/bin/bash
# IceStore start script for TeslaMate. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and ENCRYPTION_KEY, made on
#     the first start. An ENCRYPTION_KEY set in the app settings wins; it
#     must never change once Tesla tokens are saved.
#   - first start: initdb, the teslamate role and database, and the cube
#     and earthdistance extensions (made as the superuser).
#
# Then supervisord runs PostgreSQL and TeslaMate (upstream's entrypoint
# migrates the database, then starts the app).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/import"
umask 077
touch "$SECRETS"
ensure_secret DATABASE_PASS 24
ensure_secret ENCRYPTION_KEY_GEN 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DATABASE_PASS=$(secret DATABASE_PASS)
[ -n "$DATABASE_PASS" ] || { log "could not make the database password"; exit 1; }
[ -n "${ENCRYPTION_KEY:-}" ] || ENCRYPTION_KEY=$(secret ENCRYPTION_KEY_GEN)
umask 022
export DATABASE_PASS ENCRYPTION_KEY

[ -n "${DISABLE_MQTT:-}" ] || { [ -n "${MQTT_HOST:-}" ] && DISABLE_MQTT=false || DISABLE_MQTT=true; }
export DISABLE_MQTT
export IMPORT_DIR=${IMPORT_DIR:-$DATA/import}

# Blank optional settings (ZimaOS passes them as empty strings) mean default.
for v in $(compgen -e | grep -E '^(MQTT_|TESLA_|POLLING_|VIRTUAL_HOST|URL_PATH|CHECK_ORIGIN|DEFAULT_GEOFENCE|TOKEN|DATABASE_POOL_SIZE|DATABASE_TIMEOUT|TESLAFI_)'); do
  [ -n "${!v}" ] || unset "$v"
done

chown -R nonroot:nonroot "$DATA/import"

pg_setup /usr/lib/postgresql/19/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE teslamate LOGIN PASSWORD '${DATABASE_PASS}';" \
          -c "CREATE DATABASE teslamate OWNER teslamate;"
  pg_psql -d teslamate -c "CREATE EXTENSION IF NOT EXISTS cube;" \
          -c "CREATE EXTENSION IF NOT EXISTS earthdistance;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7517"
cred_note "No sign-in: open the URL and sign in with your Tesla account tokens."
cred_note "Keep ENCRYPTION_KEY (in /DATA/AppData/teslamate/data/secrets.env) with your backups."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
