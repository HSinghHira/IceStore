#!/bin/bash
# IceStore start script for ChiefOnboarding. Runs as root on every start:
#
#   - /data/secrets.env: the Django SECRET_KEY and the database password,
#     made on the first start.
#   - PostgreSQL in /data/postgres, made on the first start.
#   - BASE_URL defaults to http://localhost:7449 (only used in links in
#     emails); plain http works because HTTP_INSECURE defaults to True.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
ensure_secret DJANGO_SECRET_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret DJANGO_SECRET_KEY)
export SECRET_KEY

# ---- app settings ----
export DATABASE_URL="postgres://chiefonboarding:${DB_PASSWORD}@127.0.0.1:5432/chiefonboarding"
export BASE_URL=${BASE_URL:-${PUBLIC_URL:-http://localhost:7449}}
BASE_URL=${BASE_URL%/}
export ALLOWED_HOSTS=${ALLOWED_HOSTS:-*}
export HTTP_INSECURE=${HTTP_INSECURE:-True}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE chiefonboarding LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE chiefonboarding OWNER chiefonboarding;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7449")"
cred_note "Open the address above. The setup page makes the first admin account."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
