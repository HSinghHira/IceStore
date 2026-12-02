#!/bin/bash
# IceStore start script for Ryot. Runs as root, once per start:
#
#   - /data/secrets.env: SERVER_ADMIN_ACCESS_TOKEN, made on first start. One
#     set in the app settings wins.
#   - DATABASE_URL: the PostgreSQL inside this container, over its socket.
#   - FRONTEND_URL: used for links Ryot makes (sharing, emails). While it
#     still has [ZIMAOS-IP-ADDRESS], localhost is used and the log says so.
#   - Every other blank variable is dropped, so Ryot uses its default.
#   - first start: initdb and the ryot database and role.
#
# Then supervisord runs PostgreSQL and Ryot (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret SERVER_ADMIN_ACCESS_TOKEN 32
[ -n "${SERVER_ADMIN_ACCESS_TOKEN:-}" ] || SERVER_ADMIN_ACCESS_TOKEN=$(secret SERVER_ADMIN_ACCESS_TOKEN)
[ -n "$SERVER_ADMIN_ACCESS_TOKEN" ] || { log "could not make SERVER_ADMIN_ACCESS_TOKEN (is openssl missing?)"; exit 1; }
DATABASE_URL="postgres://ryot@localhost/ryot?host=/run/postgresql"
export SERVER_ADMIN_ACCESS_TOKEN DATABASE_URL

# ---- FRONTEND_URL ----
FRONTEND_URL=${FRONTEND_URL:-http://[ZIMAOS-IP-ADDRESS]:7039}
case $FRONTEND_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "FRONTEND_URL is still $FRONTEND_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7039, so links Ryot makes point at your server. Ryot itself works without it."
    FRONTEND_URL=${FRONTEND_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export FRONTEND_URL

# ---- every other blank variable: Ryot's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- PostgreSQL (socket only; local connections are trusted) ----
PG_PASSWORD=$(openssl rand -hex 24)
pg_setup /usr/lib/postgresql/15/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE ryot LOGIN;" \
          -c "CREATE DATABASE ryot OWNER ryot;"
  pg_stop_local
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$FRONTEND_URL")"
cred_add "ADMIN TOKEN" "$SERVER_ADMIN_ACCESS_TOKEN"
cred_note "There is no default login: the first account you make becomes the admin."
cred_note "The admin token is for Ryot's admin API; it is also in /DATA/AppData/ryot/data/secrets.env"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
