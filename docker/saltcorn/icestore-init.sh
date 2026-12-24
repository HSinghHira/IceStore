#!/bin/bash
# IceStore start script for Saltcorn. Runs as root on every start:
#
#   - /data/secrets.env: SALTCORN_SESSION_SECRET and the database password,
#     made on the first start. A value set in the app settings wins.
#   - First start: saltcorn reset-schema makes the tables (marker /data/.schema-ready).
#   - Every blank variable is dropped, so Saltcorn uses its default.
#   - First start: initdb, then the saltcorn database and role.
#
# Then supervisord runs PostgreSQL and Saltcorn (svc.sh).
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
ensure_secret SALTCORN_SESSION_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export PGHOST=127.0.0.1 PGPORT=5432 PGUSER=saltcorn PGDATABASE=saltcorn
export PGPASSWORD="$DB_PASSWORD"
export SALTCORN_SESSION_SECRET="${SALTCORN_SESSION_SECRET:-$(secret SALTCORN_SESSION_SECRET)}"
export SALTCORN_FILE_STORE="${SALTCORN_FILE_STORE:-/data/files}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$SALTCORN_FILE_STORE"

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE saltcorn LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE saltcorn OWNER saltcorn;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Saltcorn and create the first account: it becomes the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
