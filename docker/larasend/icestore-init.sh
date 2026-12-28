#!/bin/bash
# IceStore start script for Larasend. Runs as root, once per start:
#
#   - /data/secrets.env: APP_KEY (encrypts stored provider keys) and the
#     database password, made on the first start. Back it up with the data
#     folder. APP_KEY set in the app settings wins.
#   - Storage (emails, attachments) lives in /var/www/html/storage.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the larasend database and role.
#
# Then supervisord runs PostgreSQL and Larasend (svc.sh).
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
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://larasend:${DB_PASSWORD}@127.0.0.1:5432/larasend"
export DB_PASSWORD DATABASE_URL

grep -q '^APP_KEY=' "$SECRETS" || echo "APP_KEY=base64:$(openssl rand -base64 32)" >> "$SECRETS"
[ -n "${APP_KEY:-}" ] || APP_KEY=$(secret APP_KEY)
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=larasend
DB_USERNAME=larasend
[ -n "${APP_ENV:-}" ] || APP_ENV=production
[ -n "${APP_DEBUG:-}" ] || APP_DEBUG=false
[ -n "${LOG_CHANNEL:-}" ] || LOG_CHANNEL=stderr
[ -n "${QUEUE_CONNECTION:-}" ] || QUEUE_CONNECTION=database
[ -n "${CACHE_STORE:-}" ] || CACHE_STORE=database
[ -n "${SESSION_DRIVER:-}" ] || SESSION_DRIVER=database
[ -n "${MAIL_MAILER:-}" ] || MAIL_MAILER=log
export APP_KEY DB_CONNECTION DB_HOST DB_PORT DB_DATABASE DB_USERNAME APP_ENV APP_DEBUG LOG_CHANNEL QUEUE_CONNECTION CACHE_STORE SESSION_DRIVER MAIL_MAILER

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE larasend LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE larasend OWNER larasend;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "${APP_URL:-http://<your ZimaOS IP>:8462}"
cred_note "Open the app and create the first user; it owns the workspace."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
