#!/bin/bash
# IceStore start script for Sure. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY_BASE and the database password,
#     made on the first start. A value set in the app settings wins.
#   - Redis runs inside too, for the Sidekiq worker.
#   - /rails/storage (uploads) lives in /data/storage.
#   - Every blank variable is dropped, so Sure uses its default.
#   - First start: initdb, then the sure database and role.
#
# Then supervisord runs PostgreSQL and Sure (svc.sh).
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
ensure_secret SECRET_KEY_BASE 64
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export SECRET_KEY_BASE="${SECRET_KEY_BASE:-$(secret SECRET_KEY_BASE)}"
export SELF_HOSTED=true RAILS_FORCE_SSL="${RAILS_FORCE_SSL:-false}" RAILS_ASSUME_SSL="${RAILS_ASSUME_SSL:-false}"
export DB_HOST=127.0.0.1 DB_PORT=5432 POSTGRES_USER=sure POSTGRES_DB=sure
export POSTGRES_PASSWORD="$DB_PASSWORD"
export REDIS_URL=redis://127.0.0.1:6379/1
export HOME=/rails

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/storage
chown 1000:1000 /data/storage
rm -rf /rails/storage
ln -s /data/storage /rails/storage

mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE sure LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE sure OWNER sure;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Sure and create your account on the first page."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
