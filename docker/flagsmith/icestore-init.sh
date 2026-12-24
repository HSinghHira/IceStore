#!/bin/sh
# IceStore start script for Flagsmith (runs as root).
#
#   /data/postgres     PostgreSQL 18 data folder
#   /data/secrets.env  the database password and DJANGO_SECRET_KEY, made on
#                      the first start. A DJANGO_SECRET_KEY set in the app
#                      settings wins.
#
# PostgreSQL listens on 127.0.0.1 only. Flagsmith (upstream's own
# `flagsmith migrate-and-serve`) runs as "nobody"; when it stops, so does
# PostgreSQL.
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
ensure_secret DJANGO_SECRET_KEY 32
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
if ! pg psql -h /run/postgresql -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname='flagsmith'" | grep -q 1; then
  pg psql -h /run/postgresql -U postgres -v ON_ERROR_STOP=1 -q \
    -c "CREATE ROLE flagsmith LOGIN PASSWORD '$DB_PASSWORD'" \
    -c "CREATE DATABASE flagsmith OWNER flagsmith"
fi

# Empty variables from the app settings mean "use Flagsmith's default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

export DATABASE_URL="postgresql://flagsmith:${DB_PASSWORD}@127.0.0.1:5432/flagsmith"
[ -n "${DJANGO_SECRET_KEY:-}" ] || DJANGO_SECRET_KEY=$(secret DJANGO_SECRET_KEY)
export DJANGO_SECRET_KEY
export ENVIRONMENT=${ENVIRONMENT:-production}
export DJANGO_ALLOWED_HOSTS=${DJANGO_ALLOWED_HOSTS:-*}
export USE_POSTGRES_FOR_ANALYTICS=${USE_POSTGRES_FOR_ANALYTICS:-true}
url=${PUBLIC_URL:-http://localhost:7462}
url=${url%/}
export FLAGSMITH_DOMAIN=${FLAGSMITH_DOMAIN:-${url#*://}}
export FLAGSMITH_FRONTEND_URL=${FLAGSMITH_FRONTEND_URL:-$url}

cred_reset
cred_add URL "$(cred_url "$url")"
cred_note "Sign up on the first page. The first account makes the organisation."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/ &

cd /app
su-exec nobody flagsmith "$@" &
APP=$!
trap 'kill -TERM "$APP" 2>/dev/null' TERM INT
rc=0; wait "$APP" || rc=$?
wait "$APP" 2>/dev/null || true
pg pg_ctl -D "$PG" -m fast -w stop >/dev/null || true
exit "$rc"
