#!/bin/bash
# IceStore start script for HyCanvas. Runs as root, once per start:
#
#   - /data/secrets.env: JWT_SECRET (upstream refuses to start without it)
#     and the database password, made on first start.
#   - first start: initdb and the hycanvas database and role.
#
# Then supervisord runs PostgreSQL and HyCanvas (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
ensure_secret JWT_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASS)
JWT_SECRET=${JWT_SECRET:-$(secret JWT_SECRET)}
export DB_PASSWORD JWT_SECRET
export DATABASE_URL="postgresql://hycanvas:${DB_PASSWORD}@127.0.0.1:5432/hycanvas?schema=public&sslmode=disable"
umask 022

# ---- your settings: blank means HyCanvas's default ----
for v in AI_SECRET OIDC_ISSUER OIDC_CLIENT_ID OIDC_CLIENT_SECRET OIDC_ALLOWED_EMAIL_DOMAINS \
         AUTH_PASSWORD_SIGNUP_ENABLED AUTH_MAGICLINK_SIGNUP_ENABLED AUTH_OIDC_SIGNUP_ENABLED \
         SMTP_HOST SMTP_PORT SMTP_USERNAME SMTP_PASSWORD SMTP_FROM SMTP_FROM_NAME SMTP_TLS; do
  [ -n "${!v:-}" ] || unset "$v"
done
# ZimaOS apps open over plain http, where a Secure cookie is dropped and
# sign-in silently fails; https addresses keep it.
APP_URL=${APP_URL:-http://localhost:7426}
case $APP_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) APP_URL=http://localhost:7426 ;;
esac
export APP_URL=${APP_URL%/}
case $APP_URL in
  https://*) d=true ;;
  *) d=false ;;
esac
export COOKIE_SECURE=${COOKIE_SECURE:-$d}

chown -R 10001:0 "$DATA/storage"

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/16/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE hycanvas LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE hycanvas OWNER hycanvas;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
