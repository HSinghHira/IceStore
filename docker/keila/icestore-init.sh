#!/bin/bash
# IceStore start script for Keila. Runs as root on every start:
#
#   - /data/secrets.env: SECRET_KEY_BASE, HASHID_SALT, KEILA_PASSWORD and the database password,
#     made on the first start. A value set in the app settings wins.
#   - KEILA_USER and KEILA_PASSWORD make the first account on the first start.
#   - MAILER_SMTP_HOST and the sender default to placeholders, so Keila starts
#     before a mail server is set; system emails fail until they are set.
#   - Every blank variable is dropped, so Keila uses its default.
#   - First start: initdb, then the keila database and role.
#
# Then supervisord runs PostgreSQL and Keila (svc.sh).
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
ensure_secret HASHID_SALT 32
ensure_secret KEILA_PASSWORD 12
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export DB_URL="ecto://keila:${DB_PASSWORD}@127.0.0.1:5432/keila"
export SECRET_KEY_BASE="${SECRET_KEY_BASE:-$(secret SECRET_KEY_BASE)}"
export HASHID_SALT="${HASHID_SALT:-$(secret HASHID_SALT)}"
export KEILA_USER="${KEILA_USER:-admin@example.com}"
export KEILA_PASSWORD="${KEILA_PASSWORD:-$(secret KEILA_PASSWORD)}"
export PORT=4000
export URL_PORT="${URL_PORT:-7733}"
export MAILER_SMTP_HOST="${MAILER_SMTP_HOST:-localhost}"
export MAILER_SMTP_FROM_EMAIL="${MAILER_SMTP_FROM_EMAIL:-$KEILA_USER}"
export USER_CONTENT_DIR="${USER_CONTENT_DIR:-/data/uploads}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p "$USER_CONTENT_DIR"

# ---- PostgreSQL ----
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
  pg_start_local
  pg_psql -c "CREATE ROLE keila LOGIN  PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE keila OWNER keila;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add "Email" "$KEILA_USER"
cred_add "Password" "$KEILA_PASSWORD"
cred_note "The password is set on the first start. Change it in Keila under Account."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
