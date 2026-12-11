#!/bin/bash
# IceStore start script for ComposeBastion. Runs as root, once per start:
#
#   - /data/secrets.env: APP_SECRET (it also encrypts backups, so it must
#     never change) and the database password, made on first start.
#   - DATABASE_URL and REDIS_URL point at the PostgreSQL and Redis inside
#     this container; recovery points go to /data/backups.
#   - ALLOW_PRIVATE_AGENT_URLS / ALLOW_PRIVATE_WEBHOOK_URLS are on by
#     default, so agents and webhooks on the home network work.
#   - SECURE_COOKIES is off by default, because ZimaOS serves the app over
#     plain http; set it to true behind an https reverse proxy.
#   - Every other blank variable is dropped, so ComposeBastion uses its default.
#   - first start: initdb and the composebastion database and role.
#
# Then supervisord runs PostgreSQL, Redis, the web app and the worker (svc.sh).
set -euo pipefail

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

mkdir -p "$DATA/postgres" "$DATA/redis" "$DATA/backups"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret APP_SECRET 32
ensure_secret DB_PASSWORD 24
[ -n "${APP_SECRET:-}" ] || APP_SECRET=$(secret APP_SECRET)
DB_PASSWORD=$(secret DB_PASSWORD)
[ ${#APP_SECRET} -ge 32 ] && [ -n "$DB_PASSWORD" ] || { log "could not make the secrets"; exit 1; }
export APP_SECRET DB_PASSWORD POSTGRES_PASSWORD="$DB_PASSWORD"

# ---- the database, cache and folders inside this container ----
export NODE_ENV=production API_HOST=0.0.0.0 API_PORT=8080
export DATABASE_URL="postgres://composebastion:${DB_PASSWORD}@127.0.0.1:5432/composebastion"
export REDIS_URL=redis://127.0.0.1:6379
export BACKUP_DIR="$DATA/backups" WEB_DIST_DIR=/app/apps/web/dist
[ -n "${SECURE_COOKIES:-}" ] || export SECURE_COOKIES=false
# On a home server the hosts and webhooks people add are on private
# addresses (192.168.x.x), which upstream refuses by default.
[ -n "${ALLOW_PRIVATE_AGENT_URLS:-}" ] || export ALLOW_PRIVATE_AGENT_URLS=true
[ -n "${ALLOW_PRIVATE_WEBHOOK_URLS:-}" ] || export ALLOW_PRIVATE_WEBHOOK_URLS=true

# ---- every other blank variable: ComposeBastion's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret_len=${#APP_SECRET} secure_cookies=$SECURE_COOKIES backups=$BACKUP_DIR"
  exit 0
fi

chown -R redis:redis "$DATA/redis"
chown -R 1000:1000 "$DATA/backups" /var/lib/composebastion /var/cache/composebastion

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql16 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE composebastion LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE composebastion OWNER composebastion;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7246"
cred_note "Open that address and create the first owner account."
cred_note "Recovery points are saved in /DATA/AppData/composebastion/data/backups."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
