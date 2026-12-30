#!/bin/bash
# IceStore start script for HyperBot. Runs as root, once per start:
#
#   - /data/icestore/secrets.env: the database password and the first admin's
#     password, made on the first start.
#   - Every blank variable is dropped, so HyperBot uses its default.
#   - first start: initdb and the database and role.
#
# Then supervisord runs PostgreSQL, Redis, the dashboard and the bot (svc.sh).
# The dashboard step makes the first admin before the web page opens, so
# nobody else on the network can claim it.
set -euo pipefail

DATA=/data
STATE=$DATA/icestore
SECRETS=$STATE/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$STATE" "$DATA/postgres" "$DATA/redis" "$CUSTOM_PLUGIN_DIRECTORY"
chmod 700 "$STATE"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD_GEN 9
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
[ -n "${ADMIN_USERNAME:-}" ] || ADMIN_USERNAME=admin
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
[ "${#ADMIN_PASSWORD}" -ge 8 ] || { log "ADMIN_PASSWORD must have at least 8 characters"; exit 1; }
[ -n "${ADMIN_DISCORD_ID:-}" ] || ADMIN_DISCORD_ID=$ADMIN_USERNAME
export DB_PASSWORD ADMIN_USERNAME ADMIN_PASSWORD ADMIN_DISCORD_ID
export DATABASE_URL="postgresql://hyperbot:${DB_PASSWORD}@127.0.0.1:5432/hyperbot?schema=public"
export REDIS_URL=redis://127.0.0.1:6379 HOME=/home/appuser

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE hyperbot LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE hyperbot OWNER hyperbot;"
  pg_stop_local
fi
chown redis:redis "$DATA/redis"
chown -R appuser:appuser "$CUSTOM_PLUGIN_DIRECTORY"

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:8442")"
cred_add USERNAME "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the first admin, made on the first start. If you changed the login since then, use the new one."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/api/auth/status &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
