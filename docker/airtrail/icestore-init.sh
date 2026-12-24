#!/bin/bash
# IceStore start script for AirTrail. Runs as root on every start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - ORIGIN with [ZIMAOS-IP-ADDRESS] still in it: localhost is used and the
#     log says what to set.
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
export DB_URL="postgres://airtrail:${DB_PASSWORD}@127.0.0.1:5432/airtrail"
export UPLOAD_LOCATION=${UPLOAD_LOCATION:-/app/uploads}
ORIGIN=${ORIGIN:-http://[ZIMAOS-IP-ADDRESS]:7778}
case $ORIGIN in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "ORIGIN is still $ORIGIN: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7778. Until then AirTrail only works at http://localhost:7778."
    ORIGIN=${ORIGIN//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export ORIGIN

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
mkdir -p "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup $(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1) "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE airtrail LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE airtrail OWNER airtrail;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7778")"
cred_add "ADDRESS" "$ORIGIN"
cred_note "Open the address above and create the first account; it becomes the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
