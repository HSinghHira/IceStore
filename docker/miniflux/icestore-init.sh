#!/bin/bash
# IceStore start script for Miniflux. Runs as root, once per start:
#
#   - ADMIN_PASSWORD: blank means the one in /data/.admin_password, made on
#     first start. Miniflux makes the admin (CREATE_ADMIN) only while that
#     user does not exist yet; later changes are made in Settings.
#   - DATABASE_URL: the PostgreSQL inside this container, over its socket.
#   - Every other blank variable is dropped, so Miniflux uses its default.
#   - first start: initdb and the miniflux database and role.
#
# Then supervisord runs PostgreSQL and Miniflux (svc.sh).
set -euo pipefail

DATA=/data
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077

# ---- first admin ----
[ -n "${ADMIN_USERNAME:-}" ] || ADMIN_USERNAME=admin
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
[ -n "$ADMIN_PASSWORD" ] || { log "could not make an admin password (is openssl missing?)"; exit 1; }
CREATE_ADMIN=1
RUN_MIGRATIONS=1
DATABASE_URL="user=miniflux host=/run/postgresql dbname=miniflux sslmode=disable"
LISTEN_ADDR=0.0.0.0:8080
export ADMIN_USERNAME ADMIN_PASSWORD CREATE_ADMIN RUN_MIGRATIONS DATABASE_URL LISTEN_ADDR

# ---- every other blank variable: Miniflux's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL (socket only; local connections are trusted) ----
PG_PASSWORD=$(openssl rand -hex 24)
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE miniflux LOGIN;" \
          -c "CREATE DATABASE miniflux OWNER miniflux;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "${BASE_URL:-http://[ZIMAOS-IP-ADDRESS]:7038}")"
cred_add USERNAME "$ADMIN_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/miniflux/data/.admin_password"
fi
cred_note "Change it later in Miniflux under Settings."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
