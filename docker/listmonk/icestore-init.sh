#!/bin/bash
# IceStore start script for listmonk. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - LISTMONK_ADMIN_PASSWORD: blank means the one in /data/.admin_password,
#     made on first start. listmonk makes the Super Admin only when it
#     installs its tables (the first start); later changes are made in
#     listmonk under Users.
#   - LISTMONK_db__*: the PostgreSQL inside this container.
#   - Every other blank variable is dropped, so listmonk uses its default.
#   - first start: initdb and the listmonk database and role.
#
# Then supervisord runs PostgreSQL and listmonk (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /listmonk/uploads
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- first admin ----
[ -n "${LISTMONK_ADMIN_USER:-}" ] || LISTMONK_ADMIN_USER=admin
PASSWORD_SET=
if [ -n "${LISTMONK_ADMIN_PASSWORD:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  LISTMONK_ADMIN_PASSWORD=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  LISTMONK_ADMIN_PASSWORD=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export LISTMONK_ADMIN_USER LISTMONK_ADMIN_PASSWORD

# ---- database settings ----
export LISTMONK_app__address=0.0.0.0:9000
export LISTMONK_db__host=127.0.0.1 LISTMONK_db__port=5432 LISTMONK_db__user=listmonk
export LISTMONK_db__password="$DB_PASSWORD" LISTMONK_db__database=listmonk LISTMONK_db__ssl_mode=disable

# ---- every other blank variable: listmonk's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE listmonk LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE listmonk OWNER listmonk;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7056")"
cred_add USERNAME "$LISTMONK_ADMIN_USER"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in LISTMONK_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$LISTMONK_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/listmonk/data/.admin_password"
fi
cred_note "Then set Settings > General > Root URL to the address you open listmonk at."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
