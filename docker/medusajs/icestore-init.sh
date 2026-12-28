#!/bin/bash
# IceStore start script for Medusa. Runs as root, once per start:
#
#   - /data/secrets.env: JWT_SECRET, COOKIE_SECRET, the database password
#     and ADMIN_PASSWORD (the first admin user's password), made on the
#     first start.
#   - First start: the tables, Medusa's demo store (seed script) and the
#     admin user. Every start runs the migrations.
#   - Uploaded files live in /data/uploads.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the medusa database and role.
#
# Then supervisord runs PostgreSQL and Medusa (svc.sh).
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
DATABASE_URL="postgresql://medusa:${DB_PASSWORD}@127.0.0.1:5432/medusa"
export DB_PASSWORD DATABASE_URL

ensure_secret JWT_SECRET 32
ensure_secret COOKIE_SECRET 32
ensure_secret ADMIN_PASSWORD 9
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
[ -n "${COOKIE_SECRET:-}" ] || COOKIE_SECRET=$(secret COOKIE_SECRET)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
: "${ADMIN_EMAIL:=admin@example.com}"
[ -n "${MEDUSA_PUBLIC_URL:-}" ] || MEDUSA_PUBLIC_URL=http://localhost:8496
case "$MEDUSA_PUBLIC_URL" in
  *"["*) log "MEDUSA_PUBLIC_URL still says [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:8496 in the app settings, or the admin dashboard can't sign in" ;;
esac
MEDUSA_PUBLIC_URL=${MEDUSA_PUBLIC_URL%/}
ORIGINS="${MEDUSA_PUBLIC_URL},http://localhost:8496,http://127.0.0.1:9000,http://localhost:9000"
[ -n "${STORE_CORS:-}" ] || STORE_CORS="${ORIGINS},http://localhost:8000"
[ -n "${ADMIN_CORS:-}" ] || ADMIN_CORS="$ORIGINS"
[ -n "${AUTH_CORS:-}" ] || AUTH_CORS="${ORIGINS},http://localhost:8000"
REDIS_URL=redis://127.0.0.1:6379
NODE_ENV=production
MEDUSA_BACKEND_URL=$MEDUSA_PUBLIC_URL
export JWT_SECRET COOKIE_SECRET ADMIN_PASSWORD ADMIN_EMAIL MEDUSA_PUBLIC_URL STORE_CORS ADMIN_CORS AUTH_CORS REDIS_URL NODE_ENV MEDUSA_BACKEND_URL
mkdir -p /data/uploads /data/state
chown -R node:node /data/uploads /data/state

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022


# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE medusa LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE medusa OWNER medusa;"
  touch /data/state/new-store
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "${MEDUSA_PUBLIC_URL}/app"
cred_add USER "${ADMIN_EMAIL}"
cred_add PASSWORD "${ADMIN_PASSWORD}"
cred_note "Also saved in /DATA/AppData/medusajs/data/secrets.env (ADMIN_PASSWORD, with Ice- in front). It is used only when the admin user is made on the first start."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
