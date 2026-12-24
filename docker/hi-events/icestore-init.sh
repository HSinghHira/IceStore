#!/bin/bash
# IceStore start script for Hi.Events. Runs as root on every start:
#
#   - /data/secrets.env: APP_KEY, JWT_SECRET and the database password,
#     made on the first start. A value set in the app settings wins.
#   - APP_KEY (Laravel, base64) and JWT_SECRET are made on the first start.
#   - Every address Hi.Events needs is made from APP_FRONTEND_URL.
#   - /app/backend/storage (uploads) lives in /data/storage.
#   - Every blank variable is dropped, so Hi.Events uses its default.
#   - First start: initdb, then the hievents database and role.
#
# Then supervisord runs PostgreSQL and Hi.Events (svc.sh).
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
ensure_secret JWT_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

ensure_b64 APP_KEY 32
U="${APP_FRONTEND_URL:-http://localhost:7750}"
U="${U%/}"
export APP_FRONTEND_URL="$U" VITE_FRONTEND_URL="${VITE_FRONTEND_URL:-$U}"
export VITE_API_URL_CLIENT="${VITE_API_URL_CLIENT:-$U/api}" VITE_API_URL_SERVER=http://localhost:80/api
export APP_CDN_URL="${APP_CDN_URL:-$U/storage}"
export APP_KEY="${APP_KEY:-base64:$(secret APP_KEY)}"
export JWT_SECRET="${JWT_SECRET:-$(secret JWT_SECRET)}"
export DATABASE_URL="postgresql://hievents:${DB_PASSWORD}@127.0.0.1:5432/hievents"
export QUEUE_CONNECTION=redis REDIS_HOST=127.0.0.1 REDIS_PORT=6379
export LOG_CHANNEL=stderr VITE_APP_NAME="${VITE_APP_NAME:-Hi.Events}"
export MAIL_MAILER="${MAIL_MAILER:-log}" MAIL_DRIVER="${MAIL_DRIVER:-${MAIL_MAILER:-log}}"
export FILESYSTEM_PUBLIC_DISK=public FILESYSTEM_PRIVATE_DISK=local
export APP_SAAS_MODE_ENABLED=false APP_TRUSTED_PROXIES="${APP_TRUSTED_PROXIES:-*}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/storage
if [ ! -L /app/backend/storage ]; then
  cp -an /app/backend/storage/. /data/storage/
  rm -rf /app/backend/storage
  ln -s /data/storage /app/backend/storage
fi
chown -R www-data:www-data /data/storage

mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE hievents LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE hievents OWNER hievents;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Hi.Events and register: the first account makes your organisation."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
