#!/bin/bash
# IceStore start script for Razzoozle. Runs as root, once per start:
#
#   - /data/icestore/secrets.env: the database password, the first admin's
#     password and AI_KEY_ENCRYPTION_KEY, made on the first start (values
#     you set in the app settings win).
#   - Razzoozle creates the first admin (BOOTSTRAP_ADMIN_USER and
#     BOOTSTRAP_ADMIN_PASSWORD) only while it has no users yet.
#   - Every other blank variable is dropped, so Razzoozle uses its default.
#   - first start: initdb and the database and role.
#
# Then supervisord runs PostgreSQL and Razzoozle (svc.sh: migrations, then
# the server, as appuser).
set -euo pipefail

DATA=/data
STATE=$DATA/icestore
SECRETS=$STATE/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$STATE" "$DATA/postgres" "$DATA/config"
chmod 700 "$STATE"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD_GEN 9
ensure_secret AI_KEY_GEN 32
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
[ -n "${BOOTSTRAP_ADMIN_USER:-}" ] || BOOTSTRAP_ADMIN_USER=admin
[ -n "${BOOTSTRAP_ADMIN_PASSWORD:-}" ] || BOOTSTRAP_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
[ -n "${AI_KEY_ENCRYPTION_KEY:-}" ] || AI_KEY_ENCRYPTION_KEY=$(secret AI_KEY_GEN)
# the display/satellite pairing password; upstream's "PASSWORD" default is refused
[ -n "${MANAGER_PASSWORD:-}" ] || MANAGER_PASSWORD=$BOOTSTRAP_ADMIN_PASSWORD
export DB_PASSWORD BOOTSTRAP_ADMIN_USER BOOTSTRAP_ADMIN_PASSWORD AI_KEY_ENCRYPTION_KEY MANAGER_PASSWORD
export DATABASE_URL="postgresql://razzoozle:${DB_PASSWORD}@127.0.0.1:5432/razzoozle"
export CONFIG_PATH=$DATA/config PORT=3020 HOME=/home/appuser

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE razzoozle LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE razzoozle OWNER razzoozle;"
  pg_stop_local
fi
chown -R appuser:appuser "$DATA/config"

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7596/manager")"
cred_add USERNAME "$BOOTSTRAP_ADMIN_USER"
cred_add PASSWORD "$BOOTSTRAP_ADMIN_PASSWORD"
cred_note "This is the first admin, made on the first start. Players join at the same address without /manager."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3020/healthz &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
