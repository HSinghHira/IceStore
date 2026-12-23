#!/bin/bash
# IceStore start script for Forked. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - the database settings point Forked at the PostgreSQL 17 inside.
#   - every blank variable is dropped, so Forked uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and Forked (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
umask 022

export DB_URL="jdbc:postgresql://127.0.0.1:5432/forked" DB_USER=forked DB_PASSWORD
# The two ports are fixed inside the container; ZimaOS publishes them.
export PORT=8080 EDITOR_PORT=8081

# ---- your settings: blank means Forked's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE forked LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE forked OWNER forked;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
