#!/bin/bash
# IceStore start script for farmOS. Runs as root on every start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - /opt/drupal/web/sites and /opt/drupal/keys belong to www-data; fresh
#     bind folders are owned by root.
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

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

for d in /opt/drupal/web/sites /opt/drupal/keys; do
  mkdir -p "$d"
  [ "$(stat -c %U "$d")" = www-data ] || chown -R www-data:www-data "$d"
done

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE farmos LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE farmos OWNER farmos;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7774")"
cred_add "DATABASE TYPE" "PostgreSQL"
cred_add "DATABASE NAME AND USER" "farmos"
cred_add "DATABASE PASSWORD" "$DB_PASSWORD"
cred_add "DATABASE HOST" "127.0.0.1"
cred_note "On the first visit farmOS opens its installer: pick PostgreSQL and enter the values above (the host is under Advanced options)."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
