#!/bin/bash
# IceStore start script for TimeTracker. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY (upstream refuses to start without it)
#     and the database password, made on first start.
#   - /data/uploads and /data/logs (the image links to them), and
#     /data/config for installation.json.
#   - first start: initdb and the timetracker database and role.
#
# Then supervisord runs PostgreSQL and TimeTracker (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/uploads" "$DATA/logs" "$DATA/config"
cp -an /opt/timetracker-uploads.dist/. "$DATA/uploads/"
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
ensure_secret SECRET_KEY 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASS)
SECRET_KEY=${SECRET_KEY:-$(secret SECRET_KEY)}
export DB_PASSWORD SECRET_KEY
export DATABASE_URL="postgresql+psycopg2://timetracker:${DB_PASSWORD}@127.0.0.1:5432/timetracker"
export POSTGRES_DB=timetracker POSTGRES_USER=timetracker POSTGRES_PASSWORD="$DB_PASSWORD"
umask 022

# ---- your settings: blank means TimeTracker's default ----
for v in CURRENCY ROUNDING_MINUTES SINGLE_ACTIVE_TIMER ALLOW_SELF_REGISTER IDLE_TIMEOUT_MINUTES \
         ADMIN_USERNAMES AUTH_METHOD OIDC_ISSUER OIDC_CLIENT_ID OIDC_CLIENT_SECRET \
         MAIL_SERVER MAIL_PORT MAIL_USE_TLS MAIL_USERNAME MAIL_PASSWORD MAIL_DEFAULT_SENDER; do
  [ -n "${!v:-}" ] || unset "$v"
done
export ADMIN_USERNAMES=${ADMIN_USERNAMES:-admin}

# installation.json (setup finished, telemetry choice) goes in a folder the
# app can write; /data itself also holds the database and secrets.
export INSTALLATION_CONFIG_DIR=$DATA/config
chown -R 1000:1000 "$DATA/uploads" "$DATA/logs" "$DATA/config"

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/16/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE timetracker LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE timetracker OWNER timetracker;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
