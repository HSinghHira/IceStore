#!/bin/bash
# IceStore start script for Documize. Runs as root, once per start:
#
#   - /data/secrets.env: the JWT salt (DOCUMIZESALT) and the database
#     password, made on first start. Without a fixed salt Documize makes a
#     new one on every start and signs everyone out.
#   - PostgreSQL 17 in /data/postgres, with a documize database and role.
#   - Documize reads its settings from DOCUMIZE* variables: the database,
#     port 8080 and the salt are set here; DOCUMIZEOFFLINE and the rest
#     come from the app settings, blank meaning the default.
#
# Documize's own setup page then asks for your organization and the first
# admin account on the first visit.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DOCUMIZESALT 32
ensure_secret DB_PASSWORD 24
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)

export DOCUMIZEDBTYPE=postgresql
export DOCUMIZEDB="host=127.0.0.1 port=5432 dbname=documize user=documize password=${DB_PASSWORD} sslmode=disable"
export DOCUMIZEPORT=8080
export DOCUMIZESALT=$(secret DOCUMIZESALT)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

PG_PASSWORD=$(openssl rand -hex 16)
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
if ! pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='documize'" | grep -q 1; then
  pg_psql -c "CREATE ROLE documize LOGIN PASSWORD '${DB_PASSWORD}';"
else
  pg_psql -c "ALTER ROLE documize PASSWORD '${DB_PASSWORD}';"
fi
if ! pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='documize'" | grep -q 1; then
  pg_psql -c "CREATE DATABASE documize OWNER documize ENCODING 'UTF8';"
fi
pg_stop_local
chown documize:documize "$DATA"

log "Documize on port 7492: on the first visit its setup page asks for your organization and the admin account."
exec "$@"
