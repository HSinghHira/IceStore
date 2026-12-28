#!/bin/bash
# IceStore start script for GymCoach. Runs as root, once per start:
#
#   - /data/secrets.env: JWT_SECRET and the database password, made on first
#     start. JWT_SECRET set in the app settings wins.
#   - SESSION_COOKIE_SECURE blank means false, so sign-in works over plain
#     http on your network.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the gymcoach database and role.
#
# Then supervisord runs PostgreSQL and GymCoach (svc.sh).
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
DATABASE_URL="postgresql://gymcoach:${DB_PASSWORD}@127.0.0.1:5432/gymcoach?schema=public"
export DB_PASSWORD DATABASE_URL

ensure_secret JWT_SECRET 48
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
[ -n "${SESSION_COOKIE_SECURE:-}" ] || SESSION_COOKIE_SECURE=false
[ -n "${LLM_PROVIDER:-}" ] || LLM_PROVIDER=anthropic
UPLOADS_DIR=$DATA/uploads
NODE_ENV=production
export JWT_SECRET SESSION_COOKIE_SECURE LLM_PROVIDER UPLOADS_DIR NODE_ENV

# ---- every other blank variable: the app's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$DATA/uploads"
chown -R 1001:65533 "$DATA/uploads"

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE gymcoach LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE gymcoach OWNER gymcoach;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8430"
cred_note "Open the app and create your account; the first account is yours."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
