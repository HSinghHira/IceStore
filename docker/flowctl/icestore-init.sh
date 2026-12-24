#!/bin/bash
# IceStore start script for Flowctl. Runs as root on every start:
#
#   - /data/secrets.env: ADMIN_PASSWORD, KEEPER_KEY and the database password,
#     made on the first start. A value set in the app settings wins.
#   - KEEPER_KEY: the key that encrypts saved credentials (base64, 32 bytes).
#   - Every setting flowctl needs is passed as FLOWCTL_* variables, so it
#     runs without a config.toml.
#   - Every blank variable is dropped, so Flowctl uses its default.
#   - First start: initdb, then the flowctl database and role.
#
# Then supervisord runs PostgreSQL and Flowctl (svc.sh).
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
ensure_secret ADMIN_PASSWORD 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

ensure_b64 KEEPER_KEY 32
export FLOWCTL_DB__HOST=127.0.0.1 FLOWCTL_DB__PORT=5432 FLOWCTL_DB__USER=flowctl FLOWCTL_DB__DBNAME=flowctl
export FLOWCTL_DB__PASSWORD="$DB_PASSWORD"
export FLOWCTL_APP__ADMIN_USERNAME="${FLOWCTL_APP__ADMIN_USERNAME:-flowctl_admin}"
export FLOWCTL_APP__ADMIN_PASSWORD="${FLOWCTL_APP__ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}"
export FLOWCTL_APP__ROOT_URL="${FLOWCTL_APP__ROOT_URL:-http://localhost:7735}"
export FLOWCTL_APP__ADDRESS=:7000
export FLOWCTL_APP__FLOWS_DIRECTORY="${FLOWCTL_APP__FLOWS_DIRECTORY:-/data/flows}"
export FLOWCTL_APP__MAX_FILE_UPLOAD_SIZE="${FLOWCTL_APP__MAX_FILE_UPLOAD_SIZE:-104857600}"
export FLOWCTL_KEYSTORE__KEEPER_URL="${FLOWCTL_KEYSTORE__KEEPER_URL:-base64key://$(secret KEEPER_KEY | tr '+/' '-_')}"
export FLOWCTL_LOGGER__BACKEND=file
export FLOWCTL_LOGGER__LOG_DIRECTORY="${FLOWCTL_LOGGER__LOG_DIRECTORY:-/data/logs}"
export FLOWCTL_LOGGER__SCAN_INTERVAL="${FLOWCTL_LOGGER__SCAN_INTERVAL:-1h0m0s}"
export FLOWCTL_SCHEDULER__WORKERS="${FLOWCTL_SCHEDULER__WORKERS:-20}"
export FLOWCTL_SCHEDULER__CRON_SYNC_INTERVAL="${FLOWCTL_SCHEDULER__CRON_SYNC_INTERVAL:-5m0s}"
export FLOWCTL_SCHEDULER__FLOW_EXECUTION_TIMEOUT="${FLOWCTL_SCHEDULER__FLOW_EXECUTION_TIMEOUT:-1h}"
export FLOWCTL_SCHEDULER__DEFAULT_TIMEZONE="${TZ:-UTC}"
export FLOWCTL_MESSENGERS__EMAIL__PORT="${FLOWCTL_MESSENGERS__EMAIL__PORT:-587}"
export FLOWCTL_MESSENGERS__EMAIL__FROM_ADDRESS="${FLOWCTL_MESSENGERS__EMAIL__FROM_ADDRESS:-flowctl@flowctl.internal}"
export FLOWCTL_MESSENGERS__EMAIL__MAX_CONNS="${FLOWCTL_MESSENGERS__EMAIL__MAX_CONNS:-10}"
export FLOWCTL_METRICS__ENABLED="${FLOWCTL_METRICS__ENABLED:-true}"
export FLOWCTL_METRICS__PATH=/metrics

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$FLOWCTL_APP__FLOWS_DIRECTORY" "$FLOWCTL_LOGGER__LOG_DIRECTORY"

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE flowctl LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE flowctl OWNER flowctl;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add "Username" "$FLOWCTL_APP__ADMIN_USERNAME"
cred_add "Password" "$FLOWCTL_APP__ADMIN_PASSWORD"

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
