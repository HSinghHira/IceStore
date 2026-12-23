#!/bin/bash
# IceStore start script for Hive-Pal. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, JWT_SECRET,
#     BETTER_AUTH_SECRET, PROMETHEUS_API_KEY and the admin password, made on
#     the first start (values you set yourself win).
#   - PUBLIC_URL becomes FRONTEND_URL and BETTER_AUTH_URL. While it still
#     holds the [ZIMAOS-IP-ADDRESS] placeholder, http://localhost:7935 is used
#     and the log says what to set.
#   - files are stored in /data/uploads.
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and Hive-Pal (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/uploads"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret JWT_SECRET_GEN 32
ensure_secret BETTER_AUTH_SECRET_GEN 32
ensure_secret PROMETHEUS_API_KEY_GEN 24
ensure_secret ADMIN_PASSWORD_GEN 10
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET_GEN)
[ -n "${BETTER_AUTH_SECRET:-}" ] || BETTER_AUTH_SECRET=$(secret BETTER_AUTH_SECRET_GEN)
[ -n "${PROMETHEUS_API_KEY:-}" ] || PROMETHEUS_API_KEY=$(secret PROMETHEUS_API_KEY_GEN)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}

export DATABASE_URL="postgres://hivepal:${DB_PASSWORD}@127.0.0.1:5432/beekeeper"
export DB_HOST=127.0.0.1 DB_PORT=5432
export DB_PASSWORD JWT_SECRET BETTER_AUTH_SECRET PROMETHEUS_API_KEY ADMIN_PASSWORD
export NODE_ENV=production
export STORAGE_TYPE=${STORAGE_TYPE:-local} STORAGE_LOCAL_PATH=${STORAGE_LOCAL_PATH:-/data/uploads}

case ${PUBLIC_URL:-} in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    log "PUBLIC_URL still holds [ZIMAOS-IP-ADDRESS]; using http://localhost:7935."
    log "Set PUBLIC_URL to http://<your ZimaOS IP>:7935 in the app settings, or signing in from other devices fails."
    PUBLIC_URL=http://localhost:7935 ;;
esac
PUBLIC_URL=${PUBLIC_URL%/}
export FRONTEND_URL=${FRONTEND_URL:-$PUBLIC_URL} BETTER_AUTH_URL=${BETTER_AUTH_URL:-$PUBLIC_URL}

# ---- your settings: blank means Hive-Pal's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE hivepal LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE beekeeper OWNER hivepal;"
  pg_stop_local
fi

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
