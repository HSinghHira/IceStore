#!/bin/bash
# IceStore start script for Automatisch. Runs as root, once per start:
#
#   - /data/secrets.env: ENCRYPTION_KEY, WEBHOOK_SECRET_KEY, APP_SECRET_KEY
#     and the database password, made on first start.
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. Upstream's seed script makes the first admin with it
#     while the database has no user yet.
#   - first start: initdb, the automatisch database and role.
#
# Then supervisord runs PostgreSQL, Redis, Automatisch and its worker.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_secret ENCRYPTION_KEY 32
ensure_secret WEBHOOK_SECRET_KEY 32
ensure_secret APP_SECRET_KEY 32
ensure_secret DB_PASS 24
ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
WEBHOOK_SECRET_KEY=$(secret WEBHOOK_SECRET_KEY)
APP_SECRET_KEY=$(secret APP_SECRET_KEY)
POSTGRES_PASSWORD=$(secret DB_PASS)
export ENCRYPTION_KEY WEBHOOK_SECRET_KEY APP_SECRET_KEY POSTGRES_PASSWORD
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket

# ---- first admin ----
[ -n "${ADMIN_EMAIL:-}" ] || ADMIN_EMAIL=admin@example.com
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export ADMIN_EMAIL ADMIN_PASSWORD

# ---- your settings: blank means Automatisch's default ----
for v in WEBHOOK_URL LOG_LEVEL SMTP_HOST SMTP_PORT SMTP_SECURE SMTP_USER SMTP_PASSWORD FROM_EMAIL \
         ENABLE_BULLMQ_DASHBOARD BULLMQ_DASHBOARD_USERNAME BULLMQ_DASHBOARD_PASSWORD; do
  [ -n "${!v:-}" ] || unset "$v"
done
# No usage data goes to Automatisch unless you turn it on.
export TELEMETRY_ENABLED=${TELEMETRY_ENABLED:-false}
# The address people open; links, OAuth redirects and webhooks use it.
APP_URL=${APP_URL:-http://localhost:7413}
case $APP_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "APP_URL still says [ZIMAOS-IP-ADDRESS]; using http://localhost:7413 until you set your ZimaOS IP address."
    APP_URL=http://localhost:7413 ;;
esac
proto=${APP_URL%%://*}
hostport=${APP_URL#*://}; hostport=${hostport%%/*}
export PROTOCOL=$proto HOST=${hostport%%:*}
case $hostport in
  *:*) export WEB_APP_URL="$APP_URL" API_URL="$APP_URL" ;;
esac
umask 022

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE automatisch LOGIN PASSWORD '${POSTGRES_PASSWORD}';" \
          -c "CREATE DATABASE automatisch OWNER automatisch;"
  pg_stop_local
fi
chown -R redis:redis "$DATA/redis"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7413"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/automatisch/data/.admin_password"
cred_note "Only used for the first admin. Change it in your account settings after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
