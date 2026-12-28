#!/bin/bash
# IceStore start script for Feeds Fun. Runs as root, once per start:
#
#   - /data/secrets.env: FFUN_USER_SETTINGS_SECRET_KEY (encrypts the AI
#     API keys you save in the settings) and the database password, made
#     on the first start.
#   - Single-user mode, as upstream's docs/examples/single-user: no sign-in.
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the ffun database and role.
#
# Then supervisord runs PostgreSQL and Feeds Fun (svc.sh).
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
DATABASE_URL="postgresql://ffun:${DB_PASSWORD}@127.0.0.1:5432/ffun"
export DB_PASSWORD DATABASE_URL

grep -q '^FFUN_USER_SETTINGS_SECRET_KEY=' "$SECRETS" || echo "FFUN_USER_SETTINGS_SECRET_KEY=$(openssl rand -base64 32 | tr '+/' '-_')" >> "$SECRETS"
[ -n "${FFUN_USER_SETTINGS_SECRET_KEY:-}" ] || FFUN_USER_SETTINGS_SECRET_KEY=$(secret FFUN_USER_SETTINGS_SECRET_KEY)
FFUN_ENVIRONMENT=prod
FFUN_ORIGINS='["localhost"]'
FFUN_ENABLE_API_SPA=True
FFUN_AUTH_FORCE_EXTERNAL_USER_ID=dev-user
FFUN_AUTH_FORCE_EXTERNAL_IDENTITY_PROVIDER_ID=single_user
FFUN_POSTGRESQL__HOST=127.0.0.1
FFUN_POSTGRESQL__USER=ffun
FFUN_POSTGRESQL__PASSWORD=$DB_PASSWORD
FFUN_POSTGRESQL__DATABASE=ffun
[ -n "${FFUN_DISPATCHER_ENFORCE_ENTITLEMENTS:-}" ] || FFUN_DISPATCHER_ENFORCE_ENTITLEMENTS=False
[ -n "${FFUN_LIBRARIAN_TAG_PROCESSORS_CONFIG:-}" ] || FFUN_LIBRARIAN_TAG_PROCESSORS_CONFIG=/ffun/tag_processors.toml
PYTHONOPTIMIZE=1
export FFUN_USER_SETTINGS_SECRET_KEY FFUN_ENVIRONMENT FFUN_ORIGINS FFUN_ENABLE_API_SPA FFUN_AUTH_FORCE_EXTERNAL_USER_ID FFUN_AUTH_FORCE_EXTERNAL_IDENTITY_PROVIDER_ID FFUN_POSTGRESQL__HOST FFUN_POSTGRESQL__USER FFUN_POSTGRESQL__PASSWORD FFUN_POSTGRESQL__DATABASE FFUN_DISPATCHER_ENFORCE_ENTITLEMENTS FFUN_LIBRARIAN_TAG_PROCESSORS_CONFIG PYTHONOPTIMIZE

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
  pg_psql -c "CREATE ROLE ffun LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE ffun OWNER ffun;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8477"
cred_note "Single-user mode: no sign-in. Add an OpenAI or Gemini API key under Settings to turn on AI tags."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
