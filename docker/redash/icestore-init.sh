#!/bin/bash
# IceStore start script for Redash. Runs as root, once per start:
#
#   - /data/secrets.env: REDASH_COOKIE_SECRET, REDASH_SECRET_KEY, the
#     database and Redis passwords, made on the first start. Secrets set in
#     the app settings win; never change them once data source passwords
#     are saved (they are encrypted with REDASH_SECRET_KEY).
#   - first start: initdb and the redash role and database.
#
# Then supervisord runs PostgreSQL, Redis, the tables job, the Redash
# server, the scheduler and one worker for every queue.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret REDIS_PASSWORD 24
ensure_secret COOKIE_SECRET 32
ensure_secret SECRET_KEY 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
REDIS_PASSWORD=$(secret REDIS_PASSWORD)
[ -n "$DB_PASSWORD" ] && [ -n "$REDIS_PASSWORD" ] || { log "could not make the passwords"; exit 1; }
[ -n "${REDASH_COOKIE_SECRET:-}" ] || REDASH_COOKIE_SECRET=$(secret COOKIE_SECRET)
[ -n "${REDASH_SECRET_KEY:-}" ] || REDASH_SECRET_KEY=$(secret SECRET_KEY)
umask 022

export DB_PASSWORD REDIS_PASSWORD REDASH_COOKIE_SECRET REDASH_SECRET_KEY
export REDASH_DATABASE_URL="postgresql://redash:${DB_PASSWORD}@127.0.0.1:5432/redash"
export REDASH_REDIS_URL="redis://:${REDIS_PASSWORD}@127.0.0.1:6379/0"
export PYTHONUNBUFFERED=0
[ -n "${REDASH_WEB_WORKERS:-}" ] || REDASH_WEB_WORKERS=2
export REDASH_WEB_WORKERS

# Blank optional settings (ZimaOS passes them as empty strings) mean default.
for v in $(compgen -e | grep -E '^REDASH_'); do
  [ -n "${!v}" ] || unset "$v"
done

chown redis:redis "$DATA/redis"

pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE redash LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE redash OWNER redash;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7520"
cred_note "On the first visit Redash shows a setup page: make your admin account there."
cred_note "Keep /DATA/AppData/redash/data/secrets.env with your backups."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
