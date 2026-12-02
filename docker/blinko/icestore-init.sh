#!/bin/bash
# IceStore start script for Blinko. Runs as root, once per start:
#
#   - /data/secrets.env: NEXTAUTH_SECRET and the database password, made on
#     first start. A NEXTAUTH_SECRET set in the app settings wins.
#   - DATABASE_URL: the PostgreSQL inside this container.
#   - DISABLE_SECURE_COOKIE: true unless set, so sign-in works over plain
#     http on your home network (the image defaults to secure cookies).
#   - Every other blank variable is dropped, so Blinko uses its default.
#   - first start: initdb and the blinko database and role.
#
# Then supervisord runs PostgreSQL and Blinko (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /app/.blinko
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret NEXTAUTH_SECRET 32
ensure_secret DB_PASSWORD 24
[ -n "${NEXTAUTH_SECRET:-}" ] || NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET)
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$NEXTAUTH_SECRET" ] && [ -n "$DB_PASSWORD" ] || { log "could not make the secrets (is openssl missing?)"; exit 1; }
DATABASE_URL="postgresql://blinko:${DB_PASSWORD}@127.0.0.1:5432/blinko"
NEXTAUTH_URL=${NEXTAUTH_URL:-http://localhost:1111}
NEXT_PUBLIC_BASE_URL=${NEXT_PUBLIC_BASE_URL:-http://localhost:1111}
DISABLE_SECURE_COOKIE=${DISABLE_SECURE_COOKIE:-true}
export NEXTAUTH_SECRET DB_PASSWORD DATABASE_URL NEXTAUTH_URL NEXT_PUBLIC_BASE_URL DISABLE_SECURE_COOKIE

# ---- every other blank variable: Blinko's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE blinko LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE blinko OWNER blinko;"
  pg_stop_local
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
