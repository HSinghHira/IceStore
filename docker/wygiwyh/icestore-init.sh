#!/bin/bash
# IceStore start script for WYGIWYH. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY, ADMIN_PASSWORD and the database password,
#     made on the first start. A value set in the app settings wins.
#   - ADMIN_EMAIL and ADMIN_PASSWORD make the first account; WYGIWYH skips
#     it once that account exists.
#   - Every blank variable is dropped, so WYGIWYH uses its default.
#   - First start: initdb, then the wygiwyh database and role.
#
# Then supervisord runs PostgreSQL and WYGIWYH (svc.sh).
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
ensure_secret SECRET_KEY 32
ensure_secret ADMIN_PASSWORD 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export SQL_DATABASE=wygiwyh SQL_USER=wygiwyh SQL_HOST=127.0.0.1 SQL_PORT=5432
export SQL_PASSWORD="$DB_PASSWORD"
export SECRET_KEY="${SECRET_KEY:-$(secret SECRET_KEY)}"
export ADMIN_EMAIL="${ADMIN_EMAIL:-admin@example.com}"
export ADMIN_PASSWORD="${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}"
export DJANGO_ALLOWED_HOSTS="${DJANGO_ALLOWED_HOSTS:-*}"
export URL="${URL:-http://localhost:7736}"
export HTTPS_ENABLED="${HTTPS_ENABLED:-false}"
export WEB_CONCURRENCY="${WEB_CONCURRENCY:-1}" WEB_THREADS="${WEB_THREADS:-4}" TASK_WORKERS="${TASK_WORKERS:-1}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022



# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE wygiwyh LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE wygiwyh OWNER wygiwyh;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add "Email" "$ADMIN_EMAIL"
cred_add "Password" "$ADMIN_PASSWORD"
cred_note "The account is made on the first start. Change the password in WYGIWYH."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
