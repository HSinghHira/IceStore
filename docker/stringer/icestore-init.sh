#!/bin/bash
# IceStore start script for Stringer. Runs as root on every start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - /app/.env is a link to /data/stringer.env, where Stringer adds its
#     secret keys on the first start.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export ENFORCE_SSL=${ENFORCE_SSL:-false}
export DATABASE_URL="postgres://stringer:${DB_PASSWORD}@127.0.0.1:5432/stringer" PORT=8080

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

touch "$DATA/stringer.env"
chown stringer:stringer "$DATA/stringer.env"
chmod 600 "$DATA/stringer.env"
ln -sfn "$DATA/stringer.env" /app/.env

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE stringer LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE stringer OWNER stringer;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7777")"
cred_note "Open the address above and set your password."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
