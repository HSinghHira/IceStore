#!/bin/bash
# IceStore start script for Ganymede. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - DB_*: the built-in PostgreSQL (127.0.0.1:5432, database ganymede).
#   - Every blank variable is dropped, so Ganymede uses its default.
#   - first start: initdb and the ganymede database and role; every start:
#     the role's password is set again from secrets.env.
#
# Then upstream's entrypoint (PUID/PGID, folder owners, supervisord with
# PostgreSQL, the API, the worker and the web app).
set -euo pipefail

DATA=${GANYMEDE_DATA:-/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA/postgres" "$DATA/videos" "$DATA/temp" "$DATA/logs" "$DATA/config"
umask 077
touch "$SECRETS"

# ---- secrets and the built-in database ----
ensure_secret DB_PASS 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASS=$(secret DB_PASS)
DB_HOST=127.0.0.1
DB_PORT=5432
DB_USER=ganymede
DB_NAME=ganymede
export DB_PASS DB_HOST DB_PORT DB_USER DB_NAME

for v in TWITCH_CLIENT_ID TWITCH_CLIENT_SECRET; do
  case "${!v:-}" in
    ""|CHANGEME)
      log "$v is not set: make a Twitch application at https://dev.twitch.tv/console/apps and put its client ID and secret in the app settings. Ganymede can't archive anything without them."
      # Ganymede won't start with it blank; a stand-in keeps the web page up.
      export "$v=CHANGEME" ;;
  esac
done

# ---- every blank variable: Ganymede's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# trial run outside Docker: stop before the database
[ -n "${AIO_DRY_RUN:-}" ] && { env | grep -E '^(DB_HOST|DB_NAME|TWITCH_CLIENT_ID)='; exit 0; }

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/14/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE ganymede LOGIN PASSWORD '${DB_PASS}';" \
          -c "CREATE DATABASE ganymede OWNER ganymede;"
  pg_stop_local
else
  pg_start_local
  pg_psql -c "ALTER ROLE ganymede PASSWORD '${DB_PASS}';" >/dev/null
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7658"
cred_add USERNAME admin
cred_note "First sign-in: admin with upstream's default password ganymede. Change it right away under your profile."

exec "$@"
