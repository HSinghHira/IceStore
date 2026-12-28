#!/bin/bash
# IceStore start script for Solidus. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY_BASE, the database password and
#     ADMIN_PASSWORD (the first admin user's password), made on the first
#     start.
#   - First start: the tables, Solidus's seed data (countries, zones,
#     roles), the sample store with products, and the admin user. Every
#     start runs the migrations.
#   - Uploaded images live in /data/storage.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the solidus database and role.
#
# Then supervisord runs PostgreSQL and Solidus (svc.sh).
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
DATABASE_URL="postgresql://solidus:${DB_PASSWORD}@127.0.0.1:5432/solidus"
export DB_PASSWORD DATABASE_URL

ensure_secret SECRET_KEY_BASE 64
ensure_secret ADMIN_PASSWORD 9
[ -n "${SECRET_KEY_BASE:-}" ] || SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
: "${ADMIN_EMAIL:=admin@example.com}"
: "${SOLIDUS_SAMPLE_DATA:=true}"
RAILS_ENV=production
export SECRET_KEY_BASE ADMIN_PASSWORD ADMIN_EMAIL SOLIDUS_SAMPLE_DATA RAILS_ENV
mkdir -p /data/storage
chown -R solidus:solidus /data/storage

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
  pg_psql -c "CREATE ROLE solidus LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE solidus OWNER solidus;"
  mkdir -p /data/state; touch /data/state/new-store; chown -R solidus:solidus /data/state
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8506/admin"
cred_add USER "${ADMIN_EMAIL}"
cred_add PASSWORD "${ADMIN_PASSWORD}"
cred_note "Also saved in /DATA/AppData/solidus/data/secrets.env (ADMIN_PASSWORD, with Ice- in front). It is used only when the admin user is made on the first start."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
