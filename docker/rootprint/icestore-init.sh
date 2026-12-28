#!/bin/bash
# IceStore start script for Rootprint. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on the first start.
#     Rootprint makes its own sign-in secret and keeps it in the database.
#   - QUICKWIT_URL blank means http://quickwit:7280 (the second container).
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the rootprint database and role.
#
# Then supervisord runs PostgreSQL and Rootprint (svc.sh).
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
DATABASE_URL="postgresql://rootprint:${DB_PASSWORD}@127.0.0.1:5432/rootprint"
export DB_PASSWORD DATABASE_URL

[ -n "${QUICKWIT_URL:-}" ] || QUICKWIT_URL=http://rootprint-quickwit:7280
export QUICKWIT_URL

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE rootprint LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE rootprint OWNER rootprint;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "${ORIGIN:-http://<your ZimaOS IP>:8459}"
cred_note "Open the app and create the first admin account."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
