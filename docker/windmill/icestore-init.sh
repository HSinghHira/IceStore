#!/bin/bash
# IceStore start script for Windmill. Runs as root, once per start:
#
#   - /data/secrets.env: the PostgreSQL password, made on the first start.
#     Windmill connects as the database superuser: its migrations make
#     roles (windmill_admin, windmill_user) and extra databases.
#   - first start: initdb and the windmill database.
#   - the worker cache and job logs live in /data (cache, logs).
#
# Then supervisord runs PostgreSQL and Windmill (MODE=standalone: the
# server and one worker in one process).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/cache" "$DATA/logs" /tmp/windmill
umask 077
touch "$SECRETS"
ensure_secret PG_PASSWORD 24
PG_PASSWORD=$(secret PG_PASSWORD)
[ -n "$PG_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
export PG_PASSWORD

for d in cache logs; do
  if [ ! -L "/tmp/windmill/$d" ]; then
    rm -rf "/tmp/windmill/$d"
    ln -s "$DATA/$d" "/tmp/windmill/$d"
  fi
done

export DATABASE_URL="postgres://postgres:${PG_PASSWORD}@127.0.0.1:5432/windmill?sslmode=disable"
export MODE=standalone
[ -n "${BASE_URL:-}" ] || unset BASE_URL
for v in $(compgen -e | grep -E '^(NUM_WORKERS|WORKER_GROUP|RUST_LOG|DISABLE_|JSON_FMT|TIMEOUT|SMTP_|DENO_|PIP_|NPM_|BUN_|GOPROXY|CARGO_|PATH_)'); do
  [ -n "${!v}" ] || unset "$v"
done

pg_setup /usr/lib/postgresql/18/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE DATABASE windmill;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7519"
cred_add EMAIL "admin@windmill.dev"
cred_add PASSWORD "changeme"
cred_note "Windmill's own first login: sign in, then set your own email and password in the setup it shows."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
