#!/bin/bash
# IceStore start script for EverShop. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, the JWT secrets and the
#     session cookie secret, made on first start.
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. The admin is made once, with upstream's user:create,
#     after EverShop has set up its tables (svc.sh admin).
#   - first start: initdb and the evershop database and role.
#
# Then supervisord runs PostgreSQL, EverShop and the one-time admin job.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/media"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD
# EverShop 2 signs admin and customer sign-ins and some links with these;
# it refuses to sign anyone in without them.
for s in JWT_ADMIN_SECRET JWT_ADMIN_REFRESH_SECRET JWT_CUSTOMER_SECRET JWT_CUSTOMER_REFRESH_SECRET \
         CART_RECOVERY_TOKEN_SECRET ORDER_TRACKING_TOKEN_SECRET COOKIE_SECRET; do
  ensure_secret "$s" 32
  [ -n "${!s:-}" ] || export "$s=$(secret "$s")"
done
# The session cookie secret is a node-config setting (default 'keyboard cat').
export NODE_CONFIG="{\"system\":{\"session\":{\"cookieSecret\":\"${COOKIE_SECRET}\"}}}"
export SUPPRESS_NO_CONFIG_WARNING=1

# ---- first admin ----
[ -n "${ADMIN_EMAIL:-}" ] || ADMIN_EMAIL=admin@example.com
[ -n "${ADMIN_NAME:-}" ] || ADMIN_NAME=Admin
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
export ADMIN_EMAIL ADMIN_NAME ADMIN_PASSWORD
umask 022

chown -R node:node "$DATA/media"

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql16 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE evershop LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE evershop OWNER evershop;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7408/admin"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/evershop/data/.admin_password"
cred_note "Only used for the first admin. Change it in the admin after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
