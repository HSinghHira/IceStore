#!/bin/bash
# IceStore start script for Weblate. Runs as root on every start:
#
#   - /icestore/secrets.env: database and admin passwords, made on the first start.
#   - Weblate makes the admin account with that password on the first start.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret ADMIN_PASSWORD 12
ensure_secret DB_PASSWORD 24
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "$ADMIN_PASSWORD" ] || { log "could not make ADMIN_PASSWORD"; exit 1; }
export ADMIN_PASSWORD
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 POSTGRES_DB=weblate POSTGRES_USER=weblate POSTGRES_PASSWORD="$DB_PASSWORD"
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379
export WEBLATE_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD) WEBLATE_ADMIN_NAME=admin
export WEBLATE_ADMIN_EMAIL=${WEBLATE_ADMIN_EMAIL:-admin@example.com}
export WEBLATE_ALLOWED_HOSTS=${WEBLATE_ALLOWED_HOSTS:-*}
# Weblate refuses to start without it; it only shapes links in emails.
export WEBLATE_SITE_DOMAIN=${WEBLATE_SITE_DOMAIN:-localhost:7791}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/redis" /app/data /app/cache
chown redis:redis "$DATA/redis"
chown -R 1000:1000 /app/data /app/cache

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/18/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE weblate LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE weblate OWNER weblate;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7791")"
cred_add "USER" "admin"
cred_add "PASSWORD" "$WEBLATE_ADMIN_PASSWORD"
cred_note "Change the password after you sign in."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
