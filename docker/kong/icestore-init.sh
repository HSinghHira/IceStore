#!/bin/bash
# IceStore start script for Kong Gateway. Runs as root on every start:
#
#   - /data/secrets.env: the database password,
#     made on the first start. A value set in the app settings wins.
#   - Kong's database is bootstrapped on the first start and migrated on
#     every start.
#   - Every blank variable is dropped, so Kong Gateway uses its default.
#   - First start: initdb, then the kong database and role.
#
# Then supervisord runs PostgreSQL and Kong Gateway (svc.sh).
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

export KONG_DATABASE=postgres KONG_PG_HOST=127.0.0.1 KONG_PG_PORT=5432
export KONG_PG_USER=kong KONG_PG_DATABASE=kong KONG_PG_PASSWORD="$DB_PASSWORD"
export KONG_PROXY_LISTEN="0.0.0.0:8000" KONG_ADMIN_LISTEN="0.0.0.0:8001" KONG_ADMIN_GUI_LISTEN="0.0.0.0:8002"
export KONG_ADMIN_GUI_API_URL="${KONG_ADMIN_GUI_API_URL:-http://localhost:7762}"
export KONG_PROXY_ACCESS_LOG=/dev/stdout KONG_ADMIN_ACCESS_LOG=/dev/stdout
export KONG_PROXY_ERROR_LOG=/dev/stderr KONG_ADMIN_ERROR_LOG=/dev/stderr

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

true

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE kong LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE kong OWNER kong;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Kong Manager is at port 7761, the Admin API at 7762 and the proxy at 7763. The Admin API has no password: keep these ports on your home network."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
