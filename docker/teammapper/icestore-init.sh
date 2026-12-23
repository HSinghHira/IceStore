#!/bin/bash
# IceStore start script for TeamMapper. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and JWT_SECRET, made on the
#     first start (a JWT_SECRET you set yourself wins).
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and TeamMapper (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret JWT_SECRET_GEN 32
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET_GEN)

export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 POSTGRES_USER=teammapper
export POSTGRES_DATABASE=teammapper POSTGRES_PASSWORD="$DB_PASSWORD" POSTGRES_SSL=false
export DB_PASSWORD JWT_SECRET PORT=3000
export MODE=${MODE:-PROD} LOG_LEVEL=${LOG_LEVEL:-warn}
export POSTGRES_QUERY_TIMEOUT=${POSTGRES_QUERY_TIMEOUT:-100000} POSTGRES_STATEMENT_TIMEOUT=${POSTGRES_STATEMENT_TIMEOUT:-100000}
export POSTGRES_SSL_REJECT_UNAUTHORIZED=false DELETE_AFTER_DAYS=${DELETE_AFTER_DAYS:-30}

# ---- your settings: blank means TeamMapper's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE teammapper LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE teammapper OWNER teammapper;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
