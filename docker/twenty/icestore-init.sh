#!/bin/bash
# IceStore start script for Twenty. Runs as root on every start:
#
#   - /data/secrets.env: ENCRYPTION_KEY and the database password,
#     made on the first start. A value set in the app settings wins.
#   - ENCRYPTION_KEY (base64, 32 bytes) is made on the first start.
#   - The twenty role is a superuser of this local database: Twenty makes its
#     own schemas and extensions. Redis runs inside too, for the worker.
#   - Every blank variable is dropped, so Twenty uses its default.
#   - First start: initdb, then the twenty database and role.
#
# Then supervisord runs PostgreSQL and Twenty (svc.sh).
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
export DB_PASSWORD

ensure_b64 ENCRYPTION_KEY 32
export PG_DATABASE_URL="postgres://twenty:${DB_PASSWORD}@127.0.0.1:5432/twenty"
export ENCRYPTION_KEY="${ENCRYPTION_KEY:-$(secret ENCRYPTION_KEY)}"
export APP_SECRET="${APP_SECRET:-$ENCRYPTION_KEY}"
export SERVER_URL="${SERVER_URL:-http://localhost:7749}"
export REDIS_URL=redis://127.0.0.1:6379 NODE_PORT=3000
export STORAGE_TYPE="${STORAGE_TYPE:-local}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/storage
chown 1000:1000 /data/storage
rm -rf /app/packages/twenty-server/.local-storage
ln -s /data/storage /app/packages/twenty-server/.local-storage

mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE twenty LOGIN SUPERUSER PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE twenty OWNER twenty;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Twenty and sign up: the first account makes your workspace."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
