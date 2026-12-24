#!/bin/bash
# IceStore start script for Endurain. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY, FERNET_KEY and the database password,
#     made on the first start. A value set in the app settings wins.
#   - SECRET_KEY (hex) and FERNET_KEY (base64, 32 bytes) are made on the
#     first start.
#   - Activity files, images and logs are kept in /data.
#   - Every blank variable is dropped, so Endurain uses its default.
#   - First start: initdb, then the endurain database and role.
#
# Then supervisord runs PostgreSQL and Endurain (svc.sh).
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
ensure_secret SECRET_KEY 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

ensure_b64 FERNET_KEY 32
export DB_HOST=127.0.0.1 DB_PORT=5432 DB_USER=endurain DB_DATABASE=endurain
export SECRET_KEY="${SECRET_KEY:-$(secret SECRET_KEY)}"
export FERNET_KEY="${FERNET_KEY:-$(secret FERNET_KEY)}"
export ENDURAIN_HOST="${ENDURAIN_HOST:-http://localhost:7754}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/app /data/logs
chown 1000:1000 /data/app /data/logs
if [ ! -L /app/backend/data ]; then rm -rf /app/backend/data; ln -s /data/app /app/backend/data; fi
if [ ! -L /app/backend/logs ]; then rm -rf /app/backend/logs; ln -s /data/logs /app/backend/logs; fi

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE endurain LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE endurain OWNER endurain;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Endurain and create the first administrator. It asks for a setup token: find setup_token in this app's log, a little above this box."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
