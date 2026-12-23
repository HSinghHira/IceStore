#!/bin/bash
# IceStore start script for Kuvasz. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the admin password, made
#     on the first start (an ADMIN_PASSWORD you set yourself wins; Kuvasz
#     wants at least 12 characters).
#   - /config/kuvasz.yml: an empty one when there is none, since Kuvasz reads
#     it on every start. Monitors and integrations can go in it.
#   - first start: the database and its user.
#   - the CREDENTIALS box in the log shows the sign-in.
#
# Then supervisord runs PostgreSQL and Kuvasz (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /config
[ -e /config/kuvasz.yml ] || { log "first start: writing an empty /config/kuvasz.yml"; : > /config/kuvasz.yml; }
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD_GEN 9
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${ADMIN_USER:-}" ] || ADMIN_USER=admin
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)

export DATABASE_HOST=127.0.0.1 DATABASE_PORT=5432 DATABASE_NAME=kuvasz
export DATABASE_USER=kuvasz DATABASE_PASSWORD="$DB_PASSWORD"
export DB_PASSWORD ADMIN_USER ADMIN_PASSWORD

# ---- your settings: blank means Kuvasz's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/libexec/postgresql17 "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE kuvasz LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE kuvasz OWNER kuvasz;"
  pg_stop_local
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7949"
if [ "${ENABLE_AUTH:-true}" = false ]; then
  cred_note "Sign-in is off (ENABLE_AUTH=false)."
else
  cred_add USER "$ADMIN_USER"
  cred_add PASSWORD "$ADMIN_PASSWORD"
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/api/v2/health &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
