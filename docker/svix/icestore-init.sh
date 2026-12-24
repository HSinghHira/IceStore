#!/bin/sh
# IceStore start script for Svix (runs as root).
#
#   /data/postgres     PostgreSQL 18 data folder
#   /data/secrets.env  the database password, SVIX_JWT_SECRET,
#                      SVIX_MAIN_SECRET (never change it: it encrypts stored
#                      secrets) and the API token, made on the first start.
#
# PostgreSQL listens on 127.0.0.1 only. Svix runs as uid 1001 (upstream's
# user); when it stops, so does PostgreSQL.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=/data
PG=$DATA/postgres
SECRETS=$DATA/secrets.env
mkdir -p "$PG" /run/postgresql
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret SVIX_JWT_SECRET 32
ensure_secret SVIX_MAIN_SECRET 32
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
chown postgres "$PG" /run/postgresql
chmod 700 "$PG"

pg() { su-exec postgres "$@"; }

if [ ! -s "$PG/PG_VERSION" ]; then
  log "first start: creating the database"
  pw=$(mktemp); printf '%s' "$DB_PASSWORD" > "$pw"; chown postgres "$pw"
  pg initdb -D "$PG" -U postgres -E UTF8 --locale=C.UTF-8 --auth-local=trust \
    --auth-host=scram-sha-256 --pwfile="$pw" >/dev/null
  rm -f "$pw"
fi
pg pg_ctl -D "$PG" -w -t 120 -l "$PG/startup.log" \
  -o "-c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql" start >/dev/null
if ! pg psql -h /run/postgresql -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname='svix'" | grep -q 1; then
  pg psql -h /run/postgresql -U postgres -v ON_ERROR_STOP=1 -q \
    -c "CREATE ROLE svix LOGIN PASSWORD '$DB_PASSWORD'" \
    -c "CREATE DATABASE svix OWNER svix"
fi

# Empty variables from the app settings mean "use Svix's default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

export SVIX_DB_DSN="postgresql://svix:${DB_PASSWORD}@127.0.0.1:5432/svix"
[ -n "${SVIX_JWT_SECRET:-}" ] || SVIX_JWT_SECRET=$(secret SVIX_JWT_SECRET)
[ -n "${SVIX_MAIN_SECRET:-}" ] || SVIX_MAIN_SECRET=$(secret SVIX_MAIN_SECRET)
export SVIX_JWT_SECRET SVIX_MAIN_SECRET
export SVIX_QUEUE_TYPE=${SVIX_QUEUE_TYPE:-memory}
export SVIX_CACHE_TYPE=${SVIX_CACHE_TYPE:-memory}
export SVIX_ENVIRONMENT=${SVIX_ENVIRONMENT:-prod}
export SVIX_LISTEN_ADDRESS=0.0.0.0:8071

if ! grep -q '^API_TOKEN=' "$SECRETS" || [ -n "${NEW_SVIX_JWT_SECRET:-}" ]; then
  token=$(svix-server jwt generate 2>/dev/null | grep -oE 'ey[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+' | tail -1 || true)
  if [ -n "$token" ]; then
    sed -i '/^API_TOKEN=/d' "$SECRETS"
    echo "API_TOKEN=$token" >> "$SECRETS"
  else
    log "could not make an API token; run: svix-server jwt generate"
  fi
fi

cred_reset
cred_add "API URL" "http://<your ZimaOS IP>:7463"
cred_add "API TOKEN" "$(secret API_TOKEN)"
cred_note "Send it as: Authorization: Bearer <API TOKEN>. Make more with: svix-server jwt generate"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8071/api/v1/health &

su-exec 1001:1001 "$@" &
APP=$!
trap 'kill -TERM "$APP" 2>/dev/null' TERM INT
rc=0; wait "$APP" || rc=$?
wait "$APP" 2>/dev/null || true
pg pg_ctl -D "$PG" -m fast -w stop >/dev/null || true
exit "$rc"
