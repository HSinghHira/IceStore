#!/bin/bash
# IceStore start script for OurBoard. Runs as root, once per start:
#
#   - /data/secrets.env: SESSION_SIGNING_SECRET (signs sign-in cookies)
#     and the database password, made on the first start.
#   - Uploaded images and videos live in /usr/src/app/backend/localfiles.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the ourboard database and role.
#
# Then supervisord runs PostgreSQL and OurBoard (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
DATABASE_URL="postgresql://ourboard:${DB_PASSWORD}@127.0.0.1:5432/ourboard"
export DB_PASSWORD DATABASE_URL

ensure_secret SESSION_SIGNING_SECRET 32
[ -n "${SESSION_SIGNING_SECRET:-}" ] || SESSION_SIGNING_SECRET=$(secret SESSION_SIGNING_SECRET)
[ -n "${ROOT_URL:-}" ] || ROOT_URL=http://localhost:8476
case "$ROOT_URL" in
  *"["*) log "ROOT_URL still says [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:8476 in the app settings, or boards will not update live" ;;
esac
ROOT_URL=${ROOT_URL%/}
export SESSION_SIGNING_SECRET ROOT_URL
mkdir -p /usr/src/app/backend/localfiles
chown node:node /usr/src/app/backend/localfiles

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/15/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE ourboard LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE ourboard OWNER ourboard;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "${ROOT_URL}"
cred_note "No sign-in by default: anyone with a board's link can open it. Add Google or OIDC sign-in in the app settings."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
