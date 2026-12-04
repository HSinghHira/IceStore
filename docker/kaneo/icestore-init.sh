#!/bin/bash
# IceStore start script for Kaneo. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Kaneo at the PostgreSQL 17 inside this container.
#   - Every other blank variable is dropped, so Kaneo uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Kaneo (svc.sh).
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
ensure_secret AUTH_SECRET 32
[ -n "${AUTH_SECRET:-}" ] || AUTH_SECRET=$(secret AUTH_SECRET)
export AUTH_SECRET


# ---- Kaneo settings ----
export DATABASE_URL="postgresql://kaneo:${DB_PASSWORD}@127.0.0.1:5432/kaneo"
KANEO_CLIENT_URL=${KANEO_CLIENT_URL:-http://[ZIMAOS-IP-ADDRESS]:7105}
case $KANEO_CLIENT_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "KANEO_CLIENT_URL is still $KANEO_CLIENT_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7105. Until then Kaneo only works at http://localhost:7105."
    KANEO_CLIENT_URL=${KANEO_CLIENT_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export KANEO_CLIENT_URL
mkdir -p /app/apps/api/data "${TMPDIR:-/var/lib/kaneo/tmp}" && chown -R 1001:0 /app/apps/api/data "${TMPDIR:-/var/lib/kaneo/tmp}"

# ---- every other blank variable: Kaneo's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- database ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  # Kaneo sets TMPDIR to a folder only user 1001 can open; the password
  # file pg_initdb makes there must be readable by postgres.
  TMPDIR=/tmp pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE kaneo LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE kaneo OWNER kaneo;"
  pg_stop_local
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
