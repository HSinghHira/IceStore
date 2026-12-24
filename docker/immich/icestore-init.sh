#!/bin/bash
# IceStore start script for Immich. Runs as root on every start:
#
#   - /icestore/secrets.env: the database password, made on the first start.
#   - /icestore/postgres, /icestore/redis and /icestore/ml-cache: the database,
#     the job queue and the downloaded models.
#   - ICESTORE_DISABLE_ML=true leaves the machine learning service off.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export IMMICH_MEDIA_LOCATION=/data
export DB_HOSTNAME=127.0.0.1 DB_PORT=5432 DB_USERNAME=immich DB_DATABASE_NAME=immich DB_VECTOR_EXTENSION=vectorchord
export REDIS_HOSTNAME=127.0.0.1 REDIS_PORT=6379
export IMMICH_MACHINE_LEARNING_URL=${IMMICH_MACHINE_LEARNING_URL:-http://127.0.0.1:3003}
export MACHINE_LEARNING_CACHE_FOLDER=/icestore/ml-cache TRANSFORMERS_CACHE=/icestore/ml-cache

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/redis" "$DATA/ml-cache" /data
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/14/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE immich LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE immich OWNER immich;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7788")"

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
