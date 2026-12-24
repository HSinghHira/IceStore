#!/bin/bash
# IceStore start script for Khoj. Runs as root on every start:
#
#   - /data/secrets.env: KHOJ_DJANGO_SECRET_KEY, KHOJ_ADMIN_PASSWORD and the database password,
#     made on the first start. A value set in the app settings wins.
#   - The vector extension is made in the khoj database on the first start.
#   - /root/.khoj and the model caches live in /data.
#   - Every blank variable is dropped, so Khoj uses its default.
#   - First start: initdb, then the khoj database and role.
#
# Then supervisord runs PostgreSQL and Khoj (svc.sh).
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
ensure_secret KHOJ_DJANGO_SECRET_KEY 32
ensure_secret KHOJ_ADMIN_PASSWORD 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 POSTGRES_USER=khoj POSTGRES_DB=khoj
export POSTGRES_PASSWORD="$DB_PASSWORD"
export KHOJ_DJANGO_SECRET_KEY="${KHOJ_DJANGO_SECRET_KEY:-$(secret KHOJ_DJANGO_SECRET_KEY)}"
export KHOJ_ADMIN_EMAIL="${KHOJ_ADMIN_EMAIL:-admin@example.com}"
export KHOJ_ADMIN_PASSWORD="${KHOJ_ADMIN_PASSWORD:-$(secret KHOJ_ADMIN_PASSWORD)}"
export KHOJ_DEBUG="${KHOJ_DEBUG:-False}" KHOJ_NO_HTTPS="${KHOJ_NO_HTTPS:-True}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/khoj /data/cache /root
for p in /root/.khoj:/data/khoj /root/.cache:/data/cache; do
  rm -rf "${p%%:*}"
  ln -s "${p#*:}" "${p%%:*}"
done

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE khoj LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE khoj OWNER khoj;"
  pg_psql -d khoj -c "CREATE EXTENSION IF NOT EXISTS vector;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add "Admin page" "/server/admin"
cred_add "Email" "$KHOJ_ADMIN_EMAIL"
cred_add "Password" "$KHOJ_ADMIN_PASSWORD"
cred_note "Chat needs an AI model: set an API key in the app settings, or add one in the admin page."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
