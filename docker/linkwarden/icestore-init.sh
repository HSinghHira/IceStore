#!/bin/bash
# IceStore start script for Linkwarden. Runs as root, once per start:
#
#   - /icestore/secrets.env: NEXTAUTH_SECRET and the database password, made
#     on first start. A NEXTAUTH_SECRET set in the app settings wins.
#   - DATABASE_URL: the PostgreSQL inside this container.
#   - NEXTAUTH_URL: upstream's own default, http://localhost:3000/api/v1/auth.
#   - Every other blank variable is dropped, so Linkwarden uses its default.
#   - first start: initdb and the linkwarden database and role.
#
# Then supervisord runs PostgreSQL and Linkwarden (svc.sh).
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /data/data
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret NEXTAUTH_SECRET 32
ensure_secret DB_PASSWORD 24
[ -n "${NEXTAUTH_SECRET:-}" ] || NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET)
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$NEXTAUTH_SECRET" ] && [ -n "$DB_PASSWORD" ] || { log "could not make the secrets (is openssl missing?)"; exit 1; }
DATABASE_URL="postgresql://linkwarden:${DB_PASSWORD}@127.0.0.1:5432/linkwarden"
NEXTAUTH_URL=${NEXTAUTH_URL:-http://localhost:3000/api/v1/auth}
export NEXTAUTH_SECRET DB_PASSWORD DATABASE_URL NEXTAUTH_URL

# ---- every other blank variable: Linkwarden's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/15/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE linkwarden LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE linkwarden OWNER linkwarden;"
  pg_stop_local
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
