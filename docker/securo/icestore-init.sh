#!/bin/bash
# IceStore start script for Securo. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY (encrypts stored bank tokens) and the
#     database password, made on the first start. Back it up with the data
#     folder. SECRET_KEY set in the app settings wins.
#   - Attachments live in /app/data (its own folder).
#   - Every other blank variable is dropped, so the app uses its default.
#   - first start: initdb and the securo database and role.
#
# Then supervisord runs PostgreSQL and Securo (svc.sh).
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
DATABASE_URL="postgresql://securo:${DB_PASSWORD}@127.0.0.1:5432/securo"
export DB_PASSWORD DATABASE_URL

ensure_secret SECRET_KEY 32
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY)
DATABASE_URL="postgresql+asyncpg://securo:${DB_PASSWORD}@127.0.0.1:5432/securo"
REDIS_URL=redis://127.0.0.1:6379/0
STORAGE_LOCAL_PATH=/app/data/attachments
AGENTS_KNOWLEDGE_STORAGE_PATH=/app/data/agent_knowledge
[ -n "${DEBUG:-}" ] || DEBUG=false
[ -n "${TRUSTED_PROXY_HOPS:-}" ] || TRUSTED_PROXY_HOPS=1
[ -n "${TRUSTED_PROXY_NETWORKS:-}" ] || TRUSTED_PROXY_NETWORKS=127.0.0.0/8,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16
mkdir -p /app/data/attachments /app/data/agent_knowledge
export SECRET_KEY DATABASE_URL REDIS_URL STORAGE_LOCAL_PATH AGENTS_KNOWLEDGE_STORAGE_PATH DEBUG TRUSTED_PROXY_HOPS TRUSTED_PROXY_NETWORKS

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
  pg_psql -c "CREATE ROLE securo LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE securo OWNER securo;"
  pg_psql -d securo -c "CREATE EXTENSION IF NOT EXISTS vector;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "${FRONTEND_URL:-http://<your ZimaOS IP>:8464}"
cred_note "Open the app and create your account; the first account is the admin."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
