#!/bin/bash
# IceStore start script for GlitchTip. Runs as root, once per start:
#
#   - /data/secrets.env: SECRET_KEY, the database password and the admin
#     password, made on the first start (values you set yourself win).
#   - GLITCHTIP_DOMAIN: while it still holds the [ZIMAOS-IP-ADDRESS]
#     placeholder, http://localhost:7937 is used and the log says what to set.
#   - VALKEY_URL is empty, so GlitchTip uses PostgreSQL for its cache and
#     task queue; uploads go to /data/uploads.
#   - first start: the database and its user.
#
# Then supervisord runs PostgreSQL and GlitchTip (svc.sh), which migrates and
# creates the admin account once.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/uploads"
chown app:app "$DATA/uploads"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret SECRET_KEY_GEN 32
ensure_secret ADMIN_PASSWORD_GEN 10
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022

# ---- your settings: blank means GlitchTip's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

[ -n "${SECRET_KEY:-}" ] || SECRET_KEY=$(secret SECRET_KEY_GEN)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export SECRET_KEY ADMIN_PASSWORD DB_PASSWORD
export DATABASE_URL="postgres://glitchtip:${DB_PASSWORD}@127.0.0.1:5432/glitchtip"
export VALKEY_URL=${VALKEY_URL:-}
export MEDIA_ROOT=${MEDIA_ROOT:-/data/uploads}
export PORT=8000

case ${GLITCHTIP_DOMAIN:-} in
  ''|*'[ZIMAOS-IP-ADDRESS]'*)
    log "GLITCHTIP_DOMAIN still holds [ZIMAOS-IP-ADDRESS]; using http://localhost:7937."
    log "Set GLITCHTIP_DOMAIN to http://<your ZimaOS IP>:7937 in the app settings, so sign-in and the DSN addresses work from other devices."
    GLITCHTIP_DOMAIN=http://localhost:7937 ;;
esac
export GLITCHTIP_DOMAIN=${GLITCHTIP_DOMAIN%/}

# ---- PostgreSQL ----
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE glitchtip LOGIN PASSWORD '${DB_PASSWORD}';" \
          -c "CREATE DATABASE glitchtip OWNER glitchtip;"
  pg_stop_local
fi

cred_reset
cred_add URL "$(cred_url "$GLITCHTIP_DOMAIN")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "The password is set when the account is made. Change it in GlitchTip afterwards."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
