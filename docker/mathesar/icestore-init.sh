#!/bin/bash
# IceStore start script for Mathesar. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - /data/postgres: PostgreSQL 17 (the one in upstream's image); first
#     start makes it with initdb and adds the mathesar role and database.
#     The role is a superuser, as in upstream's inbuilt mode, so Mathesar can
#     make new databases on this server for you. It only listens on
#     127.0.0.1 inside the container.
#   - /data/secrets and /data/media: Mathesar's secret key and uploads.
#
# Then supervisord runs PostgreSQL and Mathesar (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/secrets" "$DATA/media"
umask 077
touch "$SECRETS"
ensure_secret POSTGRES_PASSWORD 24
POSTGRES_PASSWORD=$(secret POSTGRES_PASSWORD)
PG_PASSWORD=$(openssl rand -hex 24)   # postgres superuser; only reachable over the socket
export POSTGRES_PASSWORD
umask 022

# ---- your settings: blank means Mathesar's default ----
for v in DOMAIN_NAME MATHESAR_INSTANCE_NAME MATHESAR_LANDING_PAGE_URL MATHESAR_AUTH_LOGO_URL \
         MATHESAR_LOGIN_PAGE_BACKGROUND MATHESAR_TERMS_OF_SERVICE_URL MATHESAR_PRIVACY_POLICY_URL \
         SSO_CONFIG_DICT REQUIRE_SSO_LOGIN FILE_STORAGE_DICT MATHESAR_DJANGO_ADMIN_ENABLED \
         PER_USER_DATABASES_ENABLED WEB_CONCURRENCY DEBUG; do
  [ -n "${!v:-}" ] || unset "$v"
done
# Every app on ZimaOS is opened by the server's IP; accept any host name.
export ALLOWED_HOSTS=${ALLOWED_HOSTS:-*}

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE mathesar LOGIN SUPERUSER PASSWORD '${POSTGRES_PASSWORD}';" \
          -c "CREATE DATABASE mathesar_django OWNER mathesar;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
