#!/bin/bash
# IceStore start script for Hasura. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Hasura at the PostgreSQL 16 inside this container.
#   - Every other blank variable is dropped, so Hasura uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Hasura (svc.sh).
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD
ensure_secret HASURA_GRAPHQL_ADMIN_SECRET 32
[ -n "${HASURA_GRAPHQL_ADMIN_SECRET:-}" ] || HASURA_GRAPHQL_ADMIN_SECRET=$(secret HASURA_GRAPHQL_ADMIN_SECRET)
export HASURA_GRAPHQL_ADMIN_SECRET


# ---- Hasura settings ----
export HASURA_GRAPHQL_DATABASE_URL="postgres://hasura:${DB_PASSWORD}@127.0.0.1:5432/hasura"
export HASURA_GRAPHQL_METADATA_DATABASE_URL="$HASURA_GRAPHQL_DATABASE_URL"
export HASURA_GRAPHQL_ENABLE_CONSOLE=${HASURA_GRAPHQL_ENABLE_CONSOLE:-true}
export HASURA_GRAPHQL_SERVER_PORT=8080

# ---- every other blank variable: Hasura's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- database ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/16/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE hasura LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE hasura OWNER hasura;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7091/console")"
cred_add "ADMIN SECRET" "$HASURA_GRAPHQL_ADMIN_SECRET"
cred_note "Paste it on the console's sign-in page. Also saved in /DATA/AppData/hasura/icestore/secrets.env"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
