#!/bin/bash
# IceStore start script for Claper. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY_BASE and the database password,
#     made on the first start. A value set in the app settings wins.

#   - Every blank variable is dropped, so Claper uses its default.
#   - First start: initdb, then the claper database and role.
#
# Then supervisord runs PostgreSQL and Claper (svc.sh).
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
ensure_secret SECRET_KEY_BASE 48
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export DATABASE_URL="postgres://claper:${DB_PASSWORD}@127.0.0.1:5432/claper"
export SECRET_KEY_BASE="${SECRET_KEY_BASE:-$(secret SECRET_KEY_BASE)}"
export BASE_URL="${BASE_URL:-http://localhost:7742}"
export PRESENTATION_STORAGE="${PRESENTATION_STORAGE:-local}"
export PRESENTATION_STORAGE_DIR="${PRESENTATION_STORAGE_DIR:-/data/uploads}"
export MAIL_TRANSPORT="${MAIL_TRANSPORT:-local}"
export EMAIL_CONFIRMATION="${EMAIL_CONFIRMATION:-false}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$PRESENTATION_STORAGE_DIR"

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE claper LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE claper OWNER claper;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Claper and register to make your account."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
