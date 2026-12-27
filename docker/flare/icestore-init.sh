#!/bin/bash
# IceStore start script for Flare. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and NEXTAUTH_SECRET, made on
#     first start. A NEXTAUTH_SECRET set in the app settings wins.
#   - DATABASE_URL points at the PostgreSQL inside this container.
#   - NEXTAUTH_URL: blank means http://localhost:7593.
#   - Every other blank variable is dropped, so Flare uses its default
#     (ZimaOS passes settings left empty as empty strings).
#   - first start: initdb and the flare database and role.
#
# Then supervisord runs PostgreSQL and Flare (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret NEXTAUTH_SECRET 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
umask 022

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
[ -n "${NEXTAUTH_SECRET:-}" ] || NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET)
if [ -z "${NEXTAUTH_URL:-}" ]; then
  NEXTAUTH_URL=http://localhost:7593
  log "NEXTAUTH_URL is not set; using $NEXTAUTH_URL. Set it to the address you open Flare at, like http://192.168.1.10:7593."
fi
DATABASE_URL="postgresql://flare:${DB_PASSWORD}@127.0.0.1:5432/flare?schema=public"
export DB_PASSWORD NEXTAUTH_SECRET NEXTAUTH_URL DATABASE_URL

pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE flare LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE flare OWNER flare;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7593/setup"
cred_note "Open that page and make your account. The first account is the admin."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
