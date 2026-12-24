#!/bin/bash
# IceStore start script for Notifuse. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY and the database password,
#     made on the first start. A value set in the app settings wins.
#   - The notifuse role may create databases: Notifuse makes its system
#     database and one more for each workspace.
#   - Every blank variable is dropped, so Notifuse uses its default.
#   - First start: initdb, then the notifuse database and role.
#
# Then supervisord runs PostgreSQL and Notifuse (svc.sh).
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
ensure_secret SECRET_KEY 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export DB_HOST=127.0.0.1 DB_PORT=5432 DB_USER=notifuse DB_SSLMODE=disable
export DB_NAME="${DB_NAME:-notifuse_system}"
export SECRET_KEY="${SECRET_KEY:-$(secret SECRET_KEY)}"
export SERVER_PORT=8080 SERVER_HOST=0.0.0.0

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022



# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql18 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE notifuse LOGIN CREATEDB PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE notifuse OWNER notifuse;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open Notifuse and finish the setup wizard: it asks for your email, the API address and your mail server."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
