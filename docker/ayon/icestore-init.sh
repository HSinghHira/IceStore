#!/bin/bash
# IceStore start script for AYON. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and AYON_AUTH_PASS_PEPPER
#     (salts every password hash), made on the first start. Back it up with
#     the data folder: without the pepper no one can sign in.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the ayon database and role.
#
# Then supervisord runs PostgreSQL and AYON (svc.sh).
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
DATABASE_URL="postgresql://ayon:${DB_PASSWORD}@127.0.0.1:5432/ayon"
export DB_PASSWORD DATABASE_URL

ensure_secret AYON_AUTH_PASS_PEPPER 32
[ -n "${AYON_AUTH_PASS_PEPPER:-}" ] || AYON_AUTH_PASS_PEPPER=$(secret AYON_AUTH_PASS_PEPPER)
AYON_POSTGRES_URL="postgres://ayon:${DB_PASSWORD}@127.0.0.1:5432/ayon"
AYON_REDIS_URL=redis://127.0.0.1:6379/
export AYON_AUTH_PASS_PEPPER AYON_POSTGRES_URL AYON_REDIS_URL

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
  pg_psql -c "CREATE ROLE ayon LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE ayon OWNER ayon;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8461"
cred_note "Open the app and create the first administrator account."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
