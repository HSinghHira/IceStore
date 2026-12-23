#!/bin/bash
# IceStore start script for 4ga Boards. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY, the database password and the first
#     admin's password, made on the first start (values you set win).
#     4ga Boards creates the admin only once, on the first start; upstream's
#     fallback is demo/demo.
#   - BASE_URL: 4ga Boards builds every link from it. While it still has
#     [ZIMAOS-IP-ADDRESS], localhost is used and the log says what to do.
#   - Every other blank variable is dropped, so 4ga Boards uses its default.
#   - first start: initdb and the database and role.
#
# Then supervisord runs PostgreSQL and 4ga Boards (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres"
umask 077
touch "$SECRETS"
ensure_secret SECRET_KEY_GEN 32
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD_GEN 9
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY_GEN)
[ -n "${DEFAULT_ADMIN_EMAIL:-}" ] || DEFAULT_ADMIN_EMAIL=admin@example.com
[ -n "${DEFAULT_ADMIN_USERNAME:-}" ] || DEFAULT_ADMIN_USERNAME=admin
[ -n "${DEFAULT_ADMIN_NAME:-}" ] || DEFAULT_ADMIN_NAME=Admin
[ -n "${DEFAULT_ADMIN_PASSWORD:-}" ] || DEFAULT_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
export SECRET_KEY DB_PASSWORD DEFAULT_ADMIN_EMAIL DEFAULT_ADMIN_USERNAME DEFAULT_ADMIN_NAME DEFAULT_ADMIN_PASSWORD
export DATABASE_URL="postgresql://boards:${DB_PASSWORD}@127.0.0.1:5432/boards"
export NODE_ENV=production UPLOAD_RATE_LIMIT_STORE=${UPLOAD_RATE_LIMIT_STORE:-memory}
export PUID=${PUID:-1000} PGID=${PGID:-1000}

BASE_URL=${BASE_URL:-http://[ZIMAOS-IP-ADDRESS]:7950}
case $BASE_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "BASE_URL is still $BASE_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7950. Until then 4ga Boards only works at http://localhost:7950."
    BASE_URL=${BASE_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export BASE_URL

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE boards LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE boards OWNER boards;"
  pg_stop_local
fi

cred_reset
cred_add URL "$(cred_url "$BASE_URL")"
cred_add EMAIL "$DEFAULT_ADMIN_EMAIL"
cred_add USERNAME "$DEFAULT_ADMIN_USERNAME"
cred_add PASSWORD "$DEFAULT_ADMIN_PASSWORD"
cred_note "This is the first admin, made on the first start. Change the password in the app's settings."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:1337/ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
