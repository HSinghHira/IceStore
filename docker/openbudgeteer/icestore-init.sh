#!/bin/bash
# IceStore start script for OpenBudgeteer. Runs as root on every start:
#
#   - /data/secrets.env: the database password and the sign-in password,
#     made on the first start. A password set in the app settings wins.
#   - OpenBudgeteer is pointed at the PostgreSQL inside this container.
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
ensure_secret ADMIN_PASSWORD_MADE 12
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export CONNECTION_PROVIDER=POSTGRES CONNECTION_SERVER=127.0.0.1 CONNECTION_PORT=5432
export CONNECTION_DATABASE=openbudgeteer CONNECTION_USER=openbudgeteer CONNECTION_PASSWORD="$DB_PASSWORD"
export CONNECTION_REDIS_SERVER=127.0.0.1 CONNECTION_REDIS_PORT=6379
export APPSETTINGS_AUTH_ENABLED=${APPSETTINGS_AUTH_ENABLED:-true}
export APPSETTINGS_AUTH_USERNAME=${APPSETTINGS_AUTH_USERNAME:-admin}
[ -n "${APPSETTINGS_AUTH_PASSWORD:-}" ] || APPSETTINGS_AUTH_PASSWORD=$(secret ADMIN_PASSWORD_MADE)
export APPSETTINGS_AUTH_PASSWORD

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE openbudgeteer LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE openbudgeteer OWNER openbudgeteer;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7765")"
cred_add "USER" "$APPSETTINGS_AUTH_USERNAME"
cred_add "PASSWORD" "$APPSETTINGS_AUTH_PASSWORD"

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
