#!/bin/bash
# IceStore start script for Ideon. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and SECRET_KEY, made on the
#     first start (a SECRET_KEY you set yourself wins). Never change
#     SECRET_KEY afterwards: it also encrypts stored secrets.
#   - APP_URL: Ideon sends every redirect to this address, so it must be
#     the one you open. While it still holds the [ZIMAOS-IP-ADDRESS]
#     placeholder, a small page that says what to set is shown instead of
#     Ideon (svc.sh), and the log says the same.
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and Ideon (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /app/storage
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret SECRET_KEY_GEN 32
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY_GEN)

export DB_HOST=127.0.0.1 DB_PORT=5432 DB_NAME=ideon DB_USER=ideon DB_PASS="$DB_PASSWORD"
export DB_PASSWORD SECRET_KEY APP_PORT=3000 PORT=3000
export TIMEZONE=${TIMEZONE:-${TZ:-UTC}}

export ICESTORE_NEEDS_URL=
case ${APP_URL:-} in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    log "APP_URL still holds [ZIMAOS-IP-ADDRESS]. Ideon sends every page to that address,"
    log "so set APP_URL to http://<your ZimaOS IP>:7948 in the app settings and restart."
    log "Until then the page only shows these steps."
    ICESTORE_NEEDS_URL=1
    APP_URL=http://localhost:7948 ;;
esac
export APP_URL

# ---- your settings: blank means Ideon's default ----
for v in $(compgen -e); do
  [ "$v" != ICESTORE_NEEDS_URL ] || continue
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE ideon LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE ideon OWNER ideon;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
