#!/bin/sh
# IceStore start script for Paca.
#
#   /data/secrets.env   database, Valkey, storage, JWT and encryption keys,
#                       and the first admin password when none was set
#   /data/postgres      PostgreSQL 16      /data/valkey   Valkey
#   /data/rustfs        uploaded files     /data/plugins  installed plugins
#
# Exports every setting with IceStore defaults (blank means default), makes
# the database on the first start and starts supervisord.
set -eu
DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/valkey" "$DATA/rustfs" "$DATA/rustfs-logs" "$DATA/caddy" \
  "$DATA/plugins/backend" "$DATA/plugins/frontend" "$DATA/plugins/mcp" "$DATA/plugins/skills"

# ---- secrets, made once per install ----
SECRETS=$DATA/secrets.env
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret PACA_DB_PASSWORD 24
ensure_secret PACA_VALKEY_PASSWORD 24
ensure_secret PACA_JWT_SECRET 32
ensure_secret PACA_ENCRYPTION_KEY 32
ensure_secret PACA_STORAGE_KEY 16
ensure_secret PACA_STORAGE_SECRET 32
ensure_secret PACA_ADMIN_PASSWORD_GEN 9

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

DB_PASSWORD=$(secret PACA_DB_PASSWORD)
export VALKEY_PASSWORD=$(secret PACA_VALKEY_PASSWORD)
export STORAGE_ACCESS_KEY_ID=$(secret PACA_STORAGE_KEY)
export STORAGE_SECRET_ACCESS_KEY=$(secret PACA_STORAGE_SECRET)
export JWT_SECRET=${JWT_SECRET:-$(secret PACA_JWT_SECRET)}
export ENCRYPTION_KEY=${ENCRYPTION_KEY:-$(secret PACA_ENCRYPTION_KEY)}
export ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
if [ -n "${ADMIN_PASSWORD:-}" ]; then
  password_note="the one you set in ADMIN_PASSWORD"
else
  ADMIN_PASSWORD=$(secret PACA_ADMIN_PASSWORD_GEN)
  password_note=""
fi
export ADMIN_PASSWORD

# ---- wiring between the services (fixed) ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7472}
PUBLIC_URL=${PUBLIC_URL%/}
export PUBLIC_URL ENV=production PORT=8080
export DATABASE_URL="postgres://paca:${DB_PASSWORD}@127.0.0.1:5432/paca?sslmode=disable"
export REDIS_URL="redis://:${VALKEY_PASSWORD}@127.0.0.1:6379/0"
export STORAGE_PROVIDER=rustfs STORAGE_ENDPOINT=127.0.0.1:9000 STORAGE_USE_SSL=false
export STORAGE_BUCKET=${STORAGE_BUCKET:-paca} STORAGE_REGION=${STORAGE_REGION:-us-east-1}
# A relative address: file links follow whatever address the browser uses.
export STORAGE_PUBLIC_URL=${STORAGE_PUBLIC_URL:-/storage}
export PLUGINS_STORE=local PLUGINS_WASM_DIR=/plugins PLUGINS_FRONTEND_DIR=/plugins-frontend
export PLUGINS_MCP_DIR=/plugins-mcp PLUGINS_SKILLS_DIR=/plugins-skills
export API_URL=http://127.0.0.1:8080
case $PUBLIC_URL in
  https://*) export COOKIE_SECURE=${COOKIE_SECURE:-true} ;;
  *) export COOKIE_SECURE=${COOKIE_SECURE:-false} ;;
esac
# ---- optional settings (README variables), upstream defaults ----
export JWT_ACCESS_TTL=${JWT_ACCESS_TTL:-15m}
export JWT_REFRESH_TTL=${JWT_REFRESH_TTL:-168h}
export JWT_REFRESH_SESSION_TTL=${JWT_REFRESH_SESSION_TTL:-24h}
export AUTH_RATE_LIMIT_PER_MINUTE=${AUTH_RATE_LIMIT_PER_MINUTE:-20}
export AUTOMATION_RUN_RETENTION_DAYS=${AUTOMATION_RUN_RETENTION_DAYS:-0}
export TRUSTED_PROXY_HOPS=${TRUSTED_PROXY_HOPS:-1}
export LOG_LEVEL=${LOG_LEVEL:-info}

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(PUBLIC_URL|COOKIE_SECURE|STORAGE_PUBLIC_URL|ADMIN_USERNAME|JWT_ACCESS_TTL)=' | sort
  exit 0
fi

# ---- PostgreSQL: first start makes the database ----
mkdir -p /run/postgresql
chown postgres:postgres /run/postgresql
chown -R postgres:postgres "$DATA/postgres"
chmod 700 "$DATA/postgres"
if [ ! -s "$DATA/postgres/PG_VERSION" ]; then
  log "first start: creating the database"
  su-exec postgres /usr/libexec/postgresql16/initdb -D "$DATA/postgres" -U postgres -E UTF8 --auth-local=trust --auth-host=scram-sha-256 >/dev/null
  su-exec postgres /usr/libexec/postgresql16/pg_ctl -D "$DATA/postgres" -o "-c listen_addresses='' -c unix_socket_directories=/run/postgresql" -w start >/dev/null
  su-exec postgres /usr/libexec/postgresql16/psql -h /run/postgresql -v ON_ERROR_STOP=1 -q -v pw="$DB_PASSWORD" <<'SQL'
CREATE ROLE paca LOGIN PASSWORD :'pw';
CREATE DATABASE paca OWNER paca;
SQL
  su-exec postgres /usr/libexec/postgresql16/pg_ctl -D "$DATA/postgres" -m fast -w stop >/dev/null
fi
chown -R valkey:valkey "$DATA/valkey" 2>/dev/null || chown -R 0:0 "$DATA/valkey"
chown -R app:app "$DATA/rustfs" "$DATA/rustfs-logs" "$DATA/plugins"

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USERNAME "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
[ -n "$password_note" ] && cred_note "This is $password_note."
cred_note "Change the password after you sign in. If you changed it there, use yours."

log "starting PostgreSQL, Valkey, RustFS, the API, realtime and the gateway"
exec supervisord -c /etc/supervisor/icestore.conf
