#!/bin/bash
# IceStore start script for Mayan EDMS. Runs as root on every start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - Mayan uses the PostgreSQL and Redis inside this container.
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
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export MAYAN_DATABASES="{'default':{'ENGINE':'django.db.backends.postgresql','NAME':'mayan','PASSWORD':'${DB_PASSWORD}','USER':'mayan','HOST':'127.0.0.1'}}"
export MAYAN_CELERY_BROKER_URL=redis://127.0.0.1:6379/0
export MAYAN_CELERY_RESULT_BACKEND=redis://127.0.0.1:6379/1
export MAYAN_LOCK_MANAGER_BACKEND=mayan.apps.lock_manager.backends.redis_lock.RedisLock
export MAYAN_LOCK_MANAGER_BACKEND_ARGUMENTS="{'redis_url':'redis://127.0.0.1:6379/2'}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE mayan LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE mayan OWNER mayan;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7783")"
cred_note "The first time, the sign-in page shows the admin user and password. Change the password after you sign in."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
