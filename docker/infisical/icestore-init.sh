#!/bin/bash
# IceStore start script for Infisical. Runs as root on every start:
#
#   - /data/secrets.env: ENCRYPTION_KEY, AUTH_SECRET and the database password,
#     made on the first start. A value set in the app settings wins.
#   - ENCRYPTION_KEY (hex, 16 bytes) and AUTH_SECRET (base64, 32 bytes) are
#     made on the first start. Keep them: they unlock the stored secrets.
#   - Redis runs inside too.
#   - Every blank variable is dropped, so Infisical uses its default.
#   - First start: initdb, then the infisical database and role.
#
# Then supervisord runs PostgreSQL and Infisical (svc.sh).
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
ensure_secret ENCRYPTION_KEY 16
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

ensure_b64 AUTH_SECRET 32
export ENCRYPTION_KEY="${ENCRYPTION_KEY:-$(secret ENCRYPTION_KEY)}"
export AUTH_SECRET="${AUTH_SECRET:-$(secret AUTH_SECRET)}"
export DB_CONNECTION_URI="postgres://infisical:${DB_PASSWORD}@127.0.0.1:5432/infisical"
export REDIS_URL=redis://127.0.0.1:6379
export SITE_URL="${SITE_URL:-http://localhost:7751}"
export PORT=8080 HOST=0.0.0.0 TELEMETRY_ENABLED="${TELEMETRY_ENABLED:-false}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022



mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE infisical LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE infisical OWNER infisical;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Infisical and sign up: the first account becomes the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
