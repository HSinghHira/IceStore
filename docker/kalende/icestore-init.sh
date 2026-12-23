#!/bin/bash
# IceStore start script for Kalende. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, the setup code you type on
#     the first visit and KALENDE_SECRET (needed once you set up email),
#     made on the first start. Values you set yourself win.
#   - first start: the database and its user.
#   - the CREDENTIALS box in the log shows the setup code.
#
# Then supervisord runs PostgreSQL and Kalende (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret SETUP_CODE 12
ensure_secret APP_SECRET 32
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${KALENDE_SETUP_CODE:-}" ] || KALENDE_SETUP_CODE=$(secret SETUP_CODE)
[ -n "${KALENDE_SECRET:-}" ] || KALENDE_SECRET=$(secret APP_SECRET)

export DATABASE_URL="postgres://kalende:${DB_PASSWORD}@127.0.0.1:5432/kalende"
export DB_PASSWORD KALENDE_SETUP_CODE KALENDE_SECRET

# ---- your settings: blank means Kalende's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE kalende LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE kalende OWNER kalende;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7952"
cred_add SETUP_CODE "$KALENDE_SETUP_CODE"
cred_note "On the first visit, type the setup code, then make your admin account."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/api/health &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
