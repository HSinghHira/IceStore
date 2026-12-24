#!/bin/bash
# IceStore start script for Teable. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY, the database and the Redis passwords,
#     made on the first start. A SECRET_KEY set in the app settings wins;
#     it must never change once Teable has data.
#   - PUBLIC_ORIGIN still [ZIMAOS-IP-ADDRESS]: logged, localhost is used so
#     Teable starts.
#   - first start: initdb and the teable role and database.
#
# Then supervisord runs PostgreSQL, Redis and Teable (upstream's start
# script migrates the database, then starts the backend and plugins).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/assets"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret REDIS_PASSWORD 24
ensure_b64 SECRET_KEY_GEN 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
REDIS_PASSWORD=$(secret REDIS_PASSWORD)
[ -n "$DB_PASSWORD" ] && [ -n "$REDIS_PASSWORD" ] || { log "could not make the passwords"; exit 1; }
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY_GEN)
umask 022

PUBLIC_ORIGIN=${PUBLIC_ORIGIN:-http://[ZIMAOS-IP-ADDRESS]:7518}
case $PUBLIC_ORIGIN in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_ORIGIN is still $PUBLIC_ORIGIN: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_ORIGIN=${PUBLIC_ORIGIN//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac

export SECRET_KEY PUBLIC_ORIGIN DB_PASSWORD REDIS_PASSWORD
export PRISMA_DATABASE_URL="postgresql://teable:${DB_PASSWORD}@127.0.0.1:5432/teable"
export BACKEND_CACHE_REDIS_URI="redis://default:${REDIS_PASSWORD}@127.0.0.1:6379/0"

# Blank optional settings (ZimaOS passes them as empty strings) mean default.
for v in $(compgen -e | grep -E '^(BACKEND_|PRISMA_TRANSACTION_|NEXT_PUBLIC_|SOCIAL_AUTH_|STORAGE_PROVIDER)'); do
  [ -n "${!v}" ] || unset "$v"
done

# Teable keeps its files in /app/.assets; point it at /data/assets.
if [ ! -L /app/.assets ]; then
  rm -rf /app/.assets
  ln -s "$DATA/assets" /app/.assets
fi
chown redis:redis "$DATA/redis"

pg_setup /usr/lib/postgresql/15/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE teable LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE teable OWNER teable;"
  pg_stop_local
fi

cred_reset
cred_add URL "$(cred_url "$PUBLIC_ORIGIN")"
cred_note "Sign up on the first visit: the first account you make is yours."
cred_note "Keep /DATA/AppData/teable/data/secrets.env (SECRET_KEY) with your backups."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
