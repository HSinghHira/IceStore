#!/bin/bash
# IceStore start script for mindwendel. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY_BASE, RELEASE_COOKIE, VAULT_ENCRYPTION_KEY_BASE64 and the database password,
#     made on the first start. A value set in the app settings wins.
#   - SECRET_KEY_BASE, RELEASE_COOKIE (hex) and VAULT_ENCRYPTION_KEY_BASE64
#     (base64, 32 bytes) are made on the first start.
#   - File uploads on ideas are off: they need S3 storage. Set
#     MW_FEATURE_IDEA_FILE_UPLOAD and the OBJECT_STORAGE_* variables to use one.
#   - Every blank variable is dropped, so mindwendel uses its default.
#   - First start: initdb, then the mindwendel database and role.
#
# Then supervisord runs PostgreSQL and mindwendel (svc.sh).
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
ensure_secret SECRET_KEY_BASE 64
ensure_secret RELEASE_COOKIE 32
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

ensure_b64 VAULT_ENCRYPTION_KEY_BASE64 32
export DATABASE_HOST=127.0.0.1 DATABASE_PORT=5432 DATABASE_NAME=mindwendel DATABASE_USER=mindwendel
export DATABASE_USER_PASSWORD="$DB_PASSWORD" DATABASE_SSL=false
export SECRET_KEY_BASE="${SECRET_KEY_BASE:-$(secret SECRET_KEY_BASE)}"
export RELEASE_COOKIE="${RELEASE_COOKIE:-$(secret RELEASE_COOKIE)}"
export VAULT_ENCRYPTION_KEY_BASE64="${VAULT_ENCRYPTION_KEY_BASE64:-$(secret VAULT_ENCRYPTION_KEY_BASE64)}"
export URL_HOST="${URL_HOST:-localhost}" URL_PORT="${URL_PORT:-7759}" URL_SCHEME="${URL_SCHEME:-http}"
export MW_ENDPOINT_HTTP_PORT=4000
export MW_FEATURE_IDEA_FILE_UPLOAD="${MW_FEATURE_IDEA_FILE_UPLOAD:-false}"
export OBJECT_STORAGE_BUCKET="${OBJECT_STORAGE_BUCKET:-mindwendel}" OBJECT_STORAGE_SCHEME="${OBJECT_STORAGE_SCHEME:-http://}"
export OBJECT_STORAGE_HOST="${OBJECT_STORAGE_HOST:-127.0.0.1}" OBJECT_STORAGE_PORT="${OBJECT_STORAGE_PORT:-9000}"
export OBJECT_STORAGE_REGION="${OBJECT_STORAGE_REGION:-local}"
export OBJECT_STORAGE_USER="${OBJECT_STORAGE_USER:-unused}" OBJECT_STORAGE_PASSWORD="${OBJECT_STORAGE_PASSWORD:-unused}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

true

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE mindwendel LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE mindwendel OWNER mindwendel;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open mindwendel and start a brainstorming: no account is needed. Keep the admin link it shows to manage that brainstorming later."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
