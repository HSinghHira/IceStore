#!/bin/bash
# IceStore start script for NodeBB. Runs as root on every start:
#
#   - /data/secrets.env: the database password,
#     made on the first start. A value set in the app settings wins.
#   - NodeBB's config.json is kept in /data/config. Without it, NodeBB opens
#     its web installer; the banner shows the database to enter there.
#   - Every blank variable is dropped, so NodeBB uses its default.
#   - First start: initdb, then the nodebb database and role.
#
# Then supervisord runs PostgreSQL and NodeBB (svc.sh).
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
export DB_PASSWORD

export CONFIG_DIR=/data/config HOME=/usr/src/app

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/config /usr/src/app/public/uploads
chown 1001:1001 /data/config /usr/src/app/public/uploads

# ---- PostgreSQL ----
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE nodebb LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE nodebb OWNER nodebb;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add "DATABASE" "PostgreSQL, host 127.0.0.1, port 5432"
cred_add "DATABASE NAME AND USER" nodebb
cred_add "DATABASE PASSWORD" "$DB_PASSWORD"
cred_note "On the first start NodeBB opens its installer: pick PostgreSQL, enter the values above and create the admin account."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
