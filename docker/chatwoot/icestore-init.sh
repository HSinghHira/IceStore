#!/bin/sh
# IceStore start script for Chatwoot (runs as root, every start).
#
#   /data/secrets.env   DB_PASSWORD and SECRET_KEY_BASE (never change it)
#   /data/postgres/     PostgreSQL 18 data folder (with pgvector)
#   /data/redis/        Redis append-only file
#   /data/storage/      uploaded files (Active Storage)
#
# Blank settings from the app (ZimaOS passes them as empty strings) are
# dropped, so they mean "use Chatwoot's default".
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=${ICESTORE_DATA:-/data}
PG=$DATA/postgres
PGBIN=/usr/libexec/postgresql18
SECRETS=$DATA/secrets.env

for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7617}
PUBLIC_URL=${PUBLIC_URL%/}

mkdir -p "$PG" "$DATA/redis" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret SECRET_KEY_BASE 64
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] && [ -n "$(secret SECRET_KEY_BASE)" ] || { log "could not make the secrets (openssl)"; exit 1; }

export FRONTEND_URL=$PUBLIC_URL
export SECRET_KEY_BASE=${SECRET_KEY_BASE:-$(secret SECRET_KEY_BASE)}
export POSTGRES_HOST=127.0.0.1 POSTGRES_PORT=5432 POSTGRES_DATABASE=chatwoot
export POSTGRES_USERNAME=chatwoot POSTGRES_PASSWORD=$DB_PASSWORD
export REDIS_URL=redis://127.0.0.1:6379
export ACTIVE_STORAGE_SERVICE=${ACTIVE_STORAGE_SERVICE:-local}
export ENABLE_ACCOUNT_SIGNUP=${ENABLE_ACCOUNT_SIGNUP:-false}
export FORCE_SSL=${FORCE_SSL:-false}
export LOG_LEVEL=${LOG_LEVEL:-info}

[ -z "${ICESTORE_DRY_RUN:-}" ] || { log "dry run: FRONTEND_URL=$FRONTEND_URL"; exit 0; }

mkdir -p /run/postgresql
chown postgres:postgres "$PG" /run/postgresql
chmod 700 "$PG"
chown -R redis:redis "$DATA/redis"

as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

if [ ! -s "$PG/PG_VERSION" ]; then
  log "first start: creating the database"
  pw=$(mktemp); printf '%s' "$DB_PASSWORD" > "$pw"; chown postgres "$pw"
  as_pg "$PGBIN/initdb" -D "$PG" -U postgres -E UTF8 --locale=C.UTF-8 \
    --auth-local=trust --auth-host=scram-sha-256 --pwfile="$pw" >/dev/null
  rm -f "$pw"
fi
as_pg "$PGBIN/pg_ctl" -D "$PG" -w -t 120 -l "$PG/startup.log" \
  -o "-c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql" start >/dev/null
psql_pg() { as_pg psql -h /run/postgresql -U postgres -v ON_ERROR_STOP=1 -qtA "$@"; }
# Chatwoot enables pgvector, pg_trgm, pgcrypto and pg_stat_statements
# itself, which needs a superuser. PostgreSQL only listens on 127.0.0.1.
if [ "$(psql_pg -c "SELECT 1 FROM pg_roles WHERE rolname='chatwoot'")" != 1 ]; then
  psql_pg -c "CREATE ROLE chatwoot LOGIN SUPERUSER PASSWORD '$DB_PASSWORD'"
fi
setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 \
  --dir "$DATA/redis" --appendonly yes --daemonize yes --pidfile /tmp/icestore-redis.pid >/dev/null

cd /app
rc=0
log "preparing the database (the first start takes a few minutes)"
bundle exec rails db:chatwoot_prepare || rc=$?
redis-cli -h 127.0.0.1 shutdown nosave >/dev/null 2>&1 || true
as_pg "$PGBIN/pg_ctl" -D "$PG" -m fast -w stop >/dev/null || true
[ "$rc" = 0 ] || { log "database setup failed"; exit "$rc"; }

cred_reset
cred_add "URL" "$(cred_url "$PUBLIC_URL")"
cred_note "No login yet? Open the URL: Chatwoot asks you to make the admin account the first time."

log "starting PostgreSQL, Redis, Chatwoot and Sidekiq"
exec supervisord -c /etc/icestore-supervisord.conf
