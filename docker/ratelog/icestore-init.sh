#!/bin/bash
# IceStore start script for Ratelog. Runs as root on every start:
#
#   - /data/secrets.env: the database password,
#     made on the first start. A value set in the app settings wins.
#   - Ratelog makes its admin account (admin / admin) in its first migration.
#   - Every blank variable is dropped, so Ratelog uses its default.
#   - First start: initdb, then the ratelog database and role.
#
# Then supervisord runs PostgreSQL and Ratelog (svc.sh).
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

export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 POSTGRES_DB=ratelog POSTGRES_USER=ratelog
export POSTGRES_PASSWORD="$DB_PASSWORD" PORT=8080

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

true

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE ratelog LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE ratelog OWNER ratelog;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add USERNAME admin
cred_add PASSWORD admin
cred_note "Change the admin password in the Admin Dashboard straight away, then add your TMDB API key in the settings."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
