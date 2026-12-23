#!/bin/bash
# IceStore start script for Usertour. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and JWT_SECRET, made on
#     first start.
#   - first start: initdb and the usertour database and role.
#
# Then supervisord runs PostgreSQL, Redis and Usertour (upstream's
# start.sh: nginx, migrations, seed, then the server).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
ensure_secret JWT_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASS=$(secret DB_PASS)
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
export DB_PASS JWT_SECRET
export DATABASE_URL="postgresql://usertour:${DB_PASS}@127.0.0.1:5432/usertour?schema=usertour&sslmode=disable"
export DATABASE_DIRECT_URL="$DATABASE_URL"
umask 022

# ---- your settings: blank means Usertour's default ----
for v in EMAIL_HOST EMAIL_PORT EMAIL_USER EMAIL_PASS EMAIL_SENDER APP_HOMEPAGE_URL \
         GITHUB_AUTH_ENABLED GITHUB_CLIENT_ID GITHUB_CLIENT_SECRET GITHUB_CALLBACK_URL \
         GOOGLE_AUTH_ENABLED GOOGLE_CLIENT_ID GOOGLE_CLIENT_SECRET GOOGLE_CALLBACK_URL \
         STORAGE_PUBLIC_URL USERTOUR_COOKIE_DOMAIN ALLOW_PRIVATE_NETWORK_EGRESS; do
  [ -n "${!v:-}" ] || unset "$v"
done
export EMAIL_AUTH_ENABLED=${EMAIL_AUTH_ENABLED:-true}
export JWT_EXPIRATION_TIME=${JWT_EXPIRATION_TIME:-1h} JWT_REFRESH_EXPIRATION_TIME=${JWT_REFRESH_EXPIRATION_TIME:-7d}
export LOGIN_REDIRECT_URL=${LOGIN_REDIRECT_URL:-/env/1/flows}

chown -R redis:redis "$DATA/redis"

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE usertour LOGIN PASSWORD '${DB_PASS}';" \
          -c "CREATE DATABASE usertour OWNER usertour;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
