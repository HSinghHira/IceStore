#!/bin/bash
# IceStore start script for Receipt Wrangler. Runs as root on every start:
#
#   - /data/secrets.env: the encryption key, the secret key and the database
#     password, made on the first start. A key set in the app settings wins.
#   - Receipt Wrangler is pointed at the PostgreSQL and Redis inside.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret ENCRYPTION_KEY 16
ensure_secret SECRET_KEY 16
ensure_secret DB_PASSWORD 24
[ -n "${ENCRYPTION_KEY:-}" ] || ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
[ -n "$ENCRYPTION_KEY" ] || { log "could not make ENCRYPTION_KEY"; exit 1; }
export ENCRYPTION_KEY
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY)
[ -n "$SECRET_KEY" ] || { log "could not make SECRET_KEY"; exit 1; }
export SECRET_KEY
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export DB_ENGINE=postgresql DB_HOST=127.0.0.1 DB_PORT=5432 DB_NAME=wrangler DB_USER=wrangler
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE wrangler LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE wrangler OWNER wrangler;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7766")"
cred_note "Open the address above and sign up: the first account becomes the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
